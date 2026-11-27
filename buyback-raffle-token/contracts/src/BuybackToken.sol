// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @notice ERC-20 with hold-time tracking used for raffle eligibility.
/// @dev Fee collection is NOT implemented here. See docs/adr/ADR-001-fee-source.md.
///      TODO(decision): ADR-001 may add fee logic in `_update` or in a v4 hook instead.
contract BuybackToken is ERC20, Ownable {
    /// @dev Timestamp from which the wallet has continuously held >= minHoldBalance. 0 = not holding enough.
    mapping(address => uint64) public eligibleSince;

    /// @dev Protocol contracts, vaults, LP pools, team and exchange addresses. Never raffle-eligible.
    mapping(address => bool) public excludedFromRaffle;

    uint256 public minHoldBalance;

    event ExclusionSet(address indexed account, bool excluded);
    event MinHoldBalanceSet(uint256 value);

    constructor(string memory name_, string memory symbol_, uint256 supply, uint256 minHold, address owner_)
        ERC20(name_, symbol_)
        Ownable(owner_)
    {
        minHoldBalance = minHold;
        _mint(owner_, supply);
        excludedFromRaffle[owner_] = true;
    }

    function setExcluded(address account, bool excluded) external onlyOwner {
        excludedFromRaffle[account] = excluded;
        // Excluded accounts lose any accrued hold time.
        if (excluded) eligibleSince[account] = 0;
        emit ExclusionSet(account, excluded);
    }

    // TODO(decision): minHoldBalance changes should go through a timelock; changing it
    // retroactively affects who is eligible. Consider snapshotting it per draw.
    function setMinHoldBalance(uint256 value) external onlyOwner {
        minHoldBalance = value;
        emit MinHoldBalanceSet(value);
    }

    /// @notice Rules (must match indexer/src/eligibility.ts exactly):
    ///  - Sender: if post-transfer balance < minHoldBalance, eligibleSince resets to 0.
    ///  - Receiver: if post-transfer balance >= minHoldBalance and eligibleSince == 0, start the clock now.
    ///  - Excluded accounts are never tracked.
    function _update(address from, address to, uint256 value) internal override {
        super._update(from, to, value);

        if (from != address(0) && !excludedFromRaffle[from]) {
            if (balanceOf(from) < minHoldBalance) eligibleSince[from] = 0;
        }
        if (to != address(0) && !excludedFromRaffle[to]) {
            if (balanceOf(to) >= minHoldBalance && eligibleSince[to] == 0) {
                eligibleSince[to] = uint64(block.timestamp);
            }
        }
    }
}
