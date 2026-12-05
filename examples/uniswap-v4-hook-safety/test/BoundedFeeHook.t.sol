// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {BoundedFeeHook, IHooks, PoolKey, SwapParams, Currency, BeforeSwapDelta, BalanceDelta} from "../src/BoundedFeeHook.sol";

interface Vm {
    function roll(uint256) external;
    function prank(address) external;
    function expectRevert(bytes4) external;
}

contract BoundedFeeHookTest {
    Vm internal vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    address internal constant POOL_MANAGER = address(0xBEEF);
    address internal constant ATTACKER = address(0xBAD);
    uint24 internal constant INITIAL_FEE = 3000;

    BoundedFeeHook internal hook;

    function setUp() public {
        hook = deployHook();
    }

    /// Mines a CREATE2 salt so the hook address flags encode exactly the
    /// beforeSwap permission, as v4 hook deployment requires.
    function deployHook() internal returns (BoundedFeeHook) {
        bytes memory initCode = abi.encodePacked(type(BoundedFeeHook).creationCode, abi.encode(POOL_MANAGER, INITIAL_FEE));
        bytes32 initHash = keccak256(initCode);
        for (uint256 salt = 0;; salt++) {
            address predicted =
                address(uint160(uint256(keccak256(abi.encodePacked(bytes1(0xff), address(this), salt, initHash)))));
            if ((uint160(predicted) & 0x3FFF) == (1 << 7)) {
                BoundedFeeHook deployed = new BoundedFeeHook{salt: bytes32(salt)}(POOL_MANAGER, INITIAL_FEE);
                require(address(deployed) == predicted, "create2 prediction");
                return deployed;
            }
        }
    }

    function dynamicKey() internal view returns (PoolKey memory) {
        return PoolKey({
            currency0: Currency.wrap(address(0x1000)),
            currency1: Currency.wrap(address(0x2000)),
            fee: 0x800000, // DYNAMIC_FEE_FLAG
            tickSpacing: 60,
            hooks: IHooks(address(hook))
        });
    }

    function swapParams(int256 amount, bool zeroForOne) internal pure returns (SwapParams memory) {
        return SwapParams({zeroForOne: zeroForOne, amountSpecified: amount, sqrtPriceLimitX96: 0});
    }

    // Invariant 4: address flags encode exactly the beforeSwap permission.
    function testHookAddressFlags() public view {
        require((uint160(address(hook)) & 0x3FFF) == (1 << 7), "beforeSwap flag only");
        require(hook.isValidHookAddress(address(hook)), "own address valid");
        require(!hook.isValidHookAddress(address(0x1234)), "missing flag invalid");
        require(!hook.isValidHookAddress(address(uint160(0x3FFF))), "extra flags invalid");
    }

    // Invariant 1: non-PoolManager callers are rejected with NotPoolManager.
    function testNonPoolManagerRejectedOnBeforeSwap() public {
        PoolKey memory key = dynamicKey();
        vm.prank(ATTACKER);
        vm.expectRevert(BoundedFeeHook.NotPoolManager.selector);
        hook.beforeSwap(ATTACKER, key, swapParams(-1000, true), "");
    }

    function testNonPoolManagerRejectedOnAfterSwap() public {
        PoolKey memory key = dynamicKey();
        vm.prank(ATTACKER);
        vm.expectRevert(BoundedFeeHook.NotPoolManager.selector);
        hook.afterSwap(ATTACKER, key, swapParams(-1000, true), BalanceDelta.wrap(0), "");
    }

    // Fee path: beforeSwap returns selector, zero delta, override fee.
    function testBeforeSwapReturnsOverrideFee() public {
        PoolKey memory key = dynamicKey();
        vm.prank(POOL_MANAGER);
        (bytes4 selector, BeforeSwapDelta delta, uint24 fee) =
            hook.beforeSwap(address(this), key, swapParams(-1000, true), "");
        require(selector == IHooks.beforeSwap.selector, "selector");
        require(BeforeSwapDelta.unwrap(delta) == 0, "zero delta");
        require(fee & hook.OVERRIDE_FEE_FLAG() != 0, "override flag set");
        require((fee & hook.FEE_MASK()) == INITIAL_FEE, "fee value");
        require((fee & hook.FEE_MASK()) <= hook.MAX_FEE(), "fee bounded");
    }

    function testStaticFeePoolGetsNoOverride() public {
        PoolKey memory key = dynamicKey();
        key.fee = 3000;
        vm.prank(POOL_MANAGER);
        (, , uint24 fee) = hook.beforeSwap(address(this), key, swapParams(-1000, true), "");
        require(fee == 0, "no override for static pools");
    }

    // Fee update path: owner sets target, beforeSwap returns the new fee.
    function testFeeUpdateFlowsThroughBeforeSwap() public {
        vm.roll(block.number + hook.FEE_CHANGE_WINDOW());
        hook.setTargetFee(5000);
        PoolKey memory key = dynamicKey();
        vm.prank(POOL_MANAGER);
        (, , uint24 fee) = hook.beforeSwap(address(this), key, swapParams(1000, false), "");
        require((fee & hook.FEE_MASK()) == 5000, "updated fee returned");
    }

    function testSetTargetFeeAboveCapReverts() public {
        vm.roll(block.number + hook.FEE_CHANGE_WINDOW());
        uint24 tooHigh = hook.MAX_FEE() + 1;
        vm.expectRevert(BoundedFeeHook.FeeTooHigh.selector);
        hook.setTargetFee(tooHigh);
    }

    function testSetTargetFeeOnlyOwner() public {
        vm.roll(block.number + hook.FEE_CHANGE_WINDOW());
        vm.prank(ATTACKER);
        vm.expectRevert(BoundedFeeHook.NotOwner.selector);
        hook.setTargetFee(4000);
    }

    function testRateLimitBlocksRapidChange() public {
        vm.roll(block.number + hook.FEE_CHANGE_WINDOW());
        hook.setTargetFee(4000);
        vm.expectRevert(BoundedFeeHook.RateLimited.selector);
        hook.setTargetFee(5000);
    }

    // Invariant 2 under fuzz: any accepted target fee and any swap shape
    // still yields a returned fee at or below the cap.
    function testFuzzFeeNeverExceedsCap(uint24 targetFee, int256 amount, bool zeroForOne) public {
        vm.roll(block.number + hook.FEE_CHANGE_WINDOW());
        if (targetFee > hook.MAX_FEE()) {
            vm.expectRevert(BoundedFeeHook.FeeTooHigh.selector);
            hook.setTargetFee(targetFee);
            return;
        }
        hook.setTargetFee(targetFee);
        PoolKey memory key = dynamicKey();
        vm.prank(POOL_MANAGER);
        (, BeforeSwapDelta delta, uint24 fee) =
            hook.beforeSwap(address(this), key, swapParams(amount, zeroForOne), "");
        require(BeforeSwapDelta.unwrap(delta) == 0, "zero delta");
        require((fee & hook.FEE_MASK()) <= hook.MAX_FEE(), "fee bounded");
        require((fee & hook.FEE_MASK()) == targetFee, "fee matches target");
    }
}
