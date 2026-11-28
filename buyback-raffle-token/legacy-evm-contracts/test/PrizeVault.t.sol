// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {PrizeVault} from "../src/PrizeVault.sol";
import {IPrizeVault} from "../src/interfaces/IPrizeVault.sol";
import {BuybackToken} from "../src/BuybackToken.sol";

contract PrizeVaultTest is Test {
    BuybackToken token;
    PrizeVault vault;
    address engine = address(0xE1);
    address raffle = address(0xA1);
    address alice = address(0xA11CE);

    function setUp() public {
        token = new BuybackToken("Test", "TST", 1_000_000e18, 100e18, address(this));
        vault = new PrizeVault(token, engine, raffle);
    }

    function _fund(uint256 amount) internal returns (uint256 id) {
        token.transfer(address(vault), amount);
        vm.prank(engine);
        id = vault.createVault(amount);
    }

    function test_onlyEngineCreates() public {
        vm.expectRevert(PrizeVault.NotEngine.selector);
        vault.createVault(1);
    }

    function test_payoutMovesFundsAndClosesVault() public {
        uint256 id = _fund(500e18);
        vm.prank(raffle);
        vault.payout(id, alice);
        assertEq(token.balanceOf(alice), 500e18);
        assertEq(vault.openVaultCount(), 0);
    }

    // TODO: swap-and-pop with 3+ vaults, double payout reverts, invariant: balance == sum(open vaults)
    // TODO: BuybackToken eligibleSince rules (buy, sell below min, partial sell, excluded accounts)
}
