// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// Minimal v4-style hook safety example: bounded dynamic fee.
/// Invariants:
/// 1. Only the PoolManager may invoke callbacks.
/// 2. The returned fee never exceeds MAX_FEE.
/// 3. Fee changes are rate-limited per block window.
contract BoundedFeeHook {
    address public immutable poolManager;
    uint24 public constant MAX_FEE = 10_000; // 1.00% in hundredths of a bip
    uint24 public currentFee;
    uint256 public lastChangeBlock;

    error NotPoolManager();
    error FeeTooHigh();
    error RateLimited();

    constructor(address _poolManager, uint24 _initialFee) {
        if (_initialFee > MAX_FEE) revert FeeTooHigh();
        poolManager = _poolManager;
        currentFee = _initialFee;
        lastChangeBlock = block.number;
    }

    function beforeSwap() external view returns (uint24) {
        if (msg.sender != poolManager) revert NotPoolManager();
        return currentFee;
    }

    function setFee(uint24 newFee) external {
        if (msg.sender != poolManager) revert NotPoolManager();
        if (newFee > MAX_FEE) revert FeeTooHigh();
        if (block.number < lastChangeBlock + 10) revert RateLimited();
        currentFee = newFee;
        lastChangeBlock = block.number;
    }
}
