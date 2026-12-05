// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// Minimal local definitions mirroring the Uniswap v4-core hook shapes
/// (IHooks, PoolKey, SwapParams, BalanceDelta, BeforeSwapDelta) so this
/// example stays self-contained. These are interface shapes only, written
/// for this example; v4-core itself is not vendored or deployed here.
type Currency is address;
type BalanceDelta is int256;
type BeforeSwapDelta is int256;

struct PoolKey {
    Currency currency0;
    Currency currency1;
    uint24 fee;
    int24 tickSpacing;
    IHooks hooks;
}

struct SwapParams {
    bool zeroForOne;
    int256 amountSpecified;
    uint160 sqrtPriceLimitX96;
}

struct ModifyLiquidityParams {
    int24 tickLower;
    int24 tickUpper;
    int256 liquidityDelta;
    bytes32 salt;
}

interface IHooks {
    function beforeInitialize(address sender, PoolKey calldata key, uint160 sqrtPriceX96) external returns (bytes4);
    function afterInitialize(address sender, PoolKey calldata key, uint160 sqrtPriceX96, int24 tick) external returns (bytes4);
    function beforeAddLiquidity(address sender, PoolKey calldata key, ModifyLiquidityParams calldata params, bytes calldata hookData) external returns (bytes4);
    function afterAddLiquidity(address sender, PoolKey calldata key, ModifyLiquidityParams calldata params, BalanceDelta delta, BalanceDelta feesAccrued, bytes calldata hookData) external returns (bytes4, BalanceDelta);
    function beforeRemoveLiquidity(address sender, PoolKey calldata key, ModifyLiquidityParams calldata params, bytes calldata hookData) external returns (bytes4);
    function afterRemoveLiquidity(address sender, PoolKey calldata key, ModifyLiquidityParams calldata params, BalanceDelta delta, BalanceDelta feesAccrued, bytes calldata hookData) external returns (bytes4, BalanceDelta);
    function beforeSwap(address sender, PoolKey calldata key, SwapParams calldata params, bytes calldata hookData) external returns (bytes4, BeforeSwapDelta, uint24);
    function afterSwap(address sender, PoolKey calldata key, SwapParams calldata params, BalanceDelta delta, bytes calldata hookData) external returns (bytes4, int128);
    function beforeDonate(address sender, PoolKey calldata key, uint256 amount0, uint256 amount1, bytes calldata hookData) external returns (bytes4);
    function afterDonate(address sender, PoolKey calldata key, uint256 amount0, uint256 amount1, bytes calldata hookData) external returns (bytes4);
}

/// Bounded dynamic-fee hook for Uniswap v4-style pools.
///
/// The hook enables only the beforeSwap permission. For dynamic-fee pools it
/// returns its current target fee from beforeSwap with the v4 override flag
/// set, which is how v4 applies a hook-chosen LP fee. The target fee is set
/// by the hook owner (never by the PoolManager), is capped, and is
/// rate-limited.
///
/// Invariants:
/// 1. Only the PoolManager may invoke hook entry points.
/// 2. The fee returned from beforeSwap never exceeds MAX_FEE.
/// 3. Target-fee changes are owner-only, capped, and rate-limited.
/// 4. The hook address flags encode exactly the beforeSwap permission.
contract BoundedFeeHook is IHooks {
    // v4 LPFeeLibrary values.
    uint24 public constant DYNAMIC_FEE_FLAG = 0x800000;
    uint24 public constant OVERRIDE_FEE_FLAG = 0x400000;
    uint24 public constant FEE_MASK = 0xBFFFFF; // strips the override flag

    // v4 Hooks address-flag layout: permissions live in the low 14 bits.
    uint160 public constant ALL_HOOK_MASK = 0x3FFF;
    uint160 public constant BEFORE_SWAP_FLAG = 1 << 7;

    uint24 public constant MAX_FEE = 10_000; // 1.00% in hundredths of a bip
    uint256 public constant FEE_CHANGE_WINDOW = 10; // blocks

    address public immutable poolManager;
    address public immutable owner;
    uint24 public currentFee;
    uint256 public lastChangeBlock;

    error NotPoolManager();
    error NotOwner();
    error FeeTooHigh();
    error RateLimited();
    error InvalidHookAddress();
    error HookNotImplemented();

    constructor(address _poolManager, uint24 _initialFee) {
        if (!isValidHookAddress(address(this))) revert InvalidHookAddress();
        if (_initialFee > MAX_FEE) revert FeeTooHigh();
        poolManager = _poolManager;
        owner = msg.sender;
        currentFee = _initialFee;
        lastChangeBlock = block.number;
    }

    /// True when the address flags encode exactly the beforeSwap permission.
    function isValidHookAddress(address hookAddress) public pure returns (bool) {
        return (uint160(hookAddress) & ALL_HOOK_MASK) == BEFORE_SWAP_FLAG;
    }

    modifier onlyPoolManager() {
        if (msg.sender != poolManager) revert NotPoolManager();
        _;
    }

    /// Owner sets the target fee; beforeSwap applies it via the override flag.
    function setTargetFee(uint24 newFee) external {
        if (msg.sender != owner) revert NotOwner();
        if (newFee > MAX_FEE) revert FeeTooHigh();
        if (block.number < lastChangeBlock + FEE_CHANGE_WINDOW) revert RateLimited();
        currentFee = newFee;
        lastChangeBlock = block.number;
    }

    function beforeSwap(address, PoolKey calldata key, SwapParams calldata, bytes calldata)
        external
        onlyPoolManager
        returns (bytes4, BeforeSwapDelta, uint24)
    {
        if (key.fee != DYNAMIC_FEE_FLAG) {
            return (IHooks.beforeSwap.selector, BeforeSwapDelta.wrap(0), 0);
        }
        return (IHooks.beforeSwap.selector, BeforeSwapDelta.wrap(0), currentFee | OVERRIDE_FEE_FLAG);
    }

    // Remaining IHooks entry points are not enabled by this hook's address
    // flags. They still reject non-PoolManager callers first.
    function beforeInitialize(address, PoolKey calldata, uint160) external onlyPoolManager returns (bytes4) {
        revert HookNotImplemented();
    }

    function afterInitialize(address, PoolKey calldata, uint160, int24) external onlyPoolManager returns (bytes4) {
        revert HookNotImplemented();
    }

    function beforeAddLiquidity(address, PoolKey calldata, ModifyLiquidityParams calldata, bytes calldata)
        external
        onlyPoolManager
        returns (bytes4)
    {
        revert HookNotImplemented();
    }

    function afterAddLiquidity(address, PoolKey calldata, ModifyLiquidityParams calldata, BalanceDelta, BalanceDelta, bytes calldata)
        external
        onlyPoolManager
        returns (bytes4, BalanceDelta)
    {
        revert HookNotImplemented();
    }

    function beforeRemoveLiquidity(address, PoolKey calldata, ModifyLiquidityParams calldata, bytes calldata)
        external
        onlyPoolManager
        returns (bytes4)
    {
        revert HookNotImplemented();
    }

    function afterRemoveLiquidity(address, PoolKey calldata, ModifyLiquidityParams calldata, BalanceDelta, BalanceDelta, bytes calldata)
        external
        onlyPoolManager
        returns (bytes4, BalanceDelta)
    {
        revert HookNotImplemented();
    }

    function afterSwap(address, PoolKey calldata, SwapParams calldata, BalanceDelta, bytes calldata)
        external
        onlyPoolManager
        returns (bytes4, int128)
    {
        revert HookNotImplemented();
    }

    function beforeDonate(address, PoolKey calldata, uint256, uint256, bytes calldata)
        external
        onlyPoolManager
        returns (bytes4)
    {
        revert HookNotImplemented();
    }

    function afterDonate(address, PoolKey calldata, uint256, uint256, bytes calldata)
        external
        onlyPoolManager
        returns (bytes4)
    {
        revert HookNotImplemented();
    }
}
