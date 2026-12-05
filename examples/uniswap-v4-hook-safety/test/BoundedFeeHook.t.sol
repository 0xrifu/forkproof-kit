// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {BoundedFeeHook} from "../src/BoundedFeeHook.sol";

interface Vm { function roll(uint256) external; }

contract BoundedFeeHookTest {
    Vm internal vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);
    BoundedFeeHook internal hook;

    function setUp() public {
        hook = new BoundedFeeHook(address(this), 3000);
    }

    function testFeeNeverExceedsCap() public {
        require(hook.beforeSwap() <= hook.MAX_FEE(), "fee bounded");
    }

    function testSetFeeAboveCapReverts() public {
        try hook.setFee(hook.MAX_FEE() + 1) {
            revert("should have reverted");
        } catch {}
    }

    function testRateLimitBlocksRapidChange() public {
        vm.roll(100);
        hook.setFee(4000);
        vm.roll(105);
        try hook.setFee(5000) {
            revert("should have reverted");
        } catch {}
    }
}
