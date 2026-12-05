// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MockVault {
    uint256 public totalAssets;
    uint256 public totalShares;
    mapping(address => uint256) public sharesOf;

    function deposit(uint256 assets) external returns (uint256 shares) {
        shares = totalShares == 0 ? assets : (assets * totalShares) / totalAssets;
        totalAssets += assets;
        totalShares += shares;
        sharesOf[msg.sender] += shares;
    }

    function withdraw(uint256 shares) external returns (uint256 assets) {
        assets = (shares * totalAssets) / totalShares;
        totalAssets -= assets;
        totalShares -= shares;
        sharesOf[msg.sender] -= shares;
    }
}
