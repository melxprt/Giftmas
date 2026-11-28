// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IPrizeVault} from "./interfaces/IPrizeVault.sol";

/// @notice Receives quote-asset fees and, above a threshold, buys the token and funds a new prize vault.
/// @dev TODO(decision): the fee source and swap route depend on ADR-001 / ADR-002.
contract BuybackEngine is Ownable {
    using SafeERC20 for IERC20;

    IERC20 public immutable token;
    IERC20 public immutable quote;
    IPrizeVault public vault; // set once after deployment (circular dependency with PrizeVault)
    uint256 public buybackThreshold; // minimum quote balance to trigger a buyback
    uint16 public maxSlippageBps = 100;

    event BuybackExecuted(uint256 quoteSpent, uint256 tokensBought, uint256 vaultId);

    error VaultAlreadySet();
    error BelowThreshold();

    constructor(IERC20 token_, IERC20 quote_, uint256 threshold, address owner_) Ownable(owner_) {
        token = token_;
        quote = quote_;
        buybackThreshold = threshold;
    }

    function setVault(IPrizeVault v) external onlyOwner {
        if (address(vault) != address(0)) revert VaultAlreadySet();
        vault = v;
    }

    /// @notice Anyone may trigger once the threshold is met (keeper-friendly, no team discretion).
    function executeBuyback() external returns (uint256 vaultId) {
        uint256 spend = quote.balanceOf(address(this));
        if (spend < buybackThreshold) revert BelowThreshold();

        // TODO: swap `spend` quote -> token via the DEX router with `maxSlippageBps` and a
        // manipulation-resistant price check (TWAP / oracle). Beware sandwich attacks;
        // consider private order flow.
        uint256 bought = _swapQuoteForToken(spend);

        token.safeTransfer(address(vault), bought);
        vaultId = vault.createVault(bought);
        emit BuybackExecuted(spend, bought, vaultId);
    }

    function _swapQuoteForToken(uint256 /*quoteIn*/) internal virtual returns (uint256 /*tokenOut*/) {
        revert("TODO: DEX integration (ADR-001)");
    }
}
