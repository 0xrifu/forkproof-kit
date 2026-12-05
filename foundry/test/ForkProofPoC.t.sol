// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {MockVault} from "../src/MockVault.sol";

contract ForkProofPoCTest {
    MockVault internal vault;

    function setUp() public {
        vault = new MockVault();
    }

    function testDepositMintsProRataShares() public {
        uint256 shares = vault.deposit(100);
        require(shares == 100, "first deposit mints 1:1");
        require(vault.totalAssets() == 100, "assets tracked");
    }

    function testWithdrawPaysProRata() public {
        vault.deposit(100);
        uint256 assets = vault.withdraw(40);
        require(assets == 40, "withdrawal pays pro rata");
        require(vault.totalShares() == 60, "shares burned");
    }
}
