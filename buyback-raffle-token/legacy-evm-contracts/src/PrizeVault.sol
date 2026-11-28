// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {IPrizeVault} from "./interfaces/IPrizeVault.sol";

/// @notice One contract holding every prize vault. This single address is what gets labeled
///         "protocol-controlled" on explorers, instead of thousands of separate wallets.
/// @dev No owner function can withdraw funds. Only `raffle` can trigger payouts.
contract PrizeVault is IPrizeVault {
    using SafeERC20 for IERC20;

    IERC20 public immutable token;
    address public immutable engine; // may create vaults
    address public immutable raffle; // may pay out / expire vaults

    struct Vault {
        uint256 amount;
        Status status;
        uint64 createdAt;
        uint256 openIndex; // position in openIds while Open
    }

    uint256 public nextId = 1;
    mapping(uint256 => Vault) public vaults;
    uint256[] private openIds;

    error NotEngine();
    error NotRaffle();
    error NotOpen();

    constructor(IERC20 token_, address engine_, address raffle_) {
        token = token_;
        engine = engine_;
        raffle = raffle_;
    }

    /// @dev Engine transfers `amount` tokens to this contract BEFORE calling.
    // TODO: verify balance accounting (balanceOf >= sum of open vaults) to guard against a buggy caller.
    function createVault(uint256 amount) external returns (uint256 id) {
        if (msg.sender != engine) revert NotEngine();
        id = nextId++;
        vaults[id] = Vault(amount, Status.Open, uint64(block.timestamp), openIds.length);
        openIds.push(id);
        emit VaultCreated(id, amount);
    }

    function payout(uint256 id, address to) external {
        if (msg.sender != raffle) revert NotRaffle();
        Vault storage v = vaults[id];
        if (v.status != Status.Open) revert NotOpen();
        v.status = Status.Claimed;
        _removeOpen(v.openIndex);
        token.safeTransfer(to, v.amount);
        emit VaultPaidOut(id, to, v.amount);
    }

    // TODO: expiry flow. Unclaimed prizes after the claim window should return value to the pool
    // (re-open as a fresh vault or fold into the next buyback). Decide in PRD review.

    function openVaultCount() external view returns (uint256) { return openIds.length; }
    function openVaultAt(uint256 index) external view returns (uint256) { return openIds[index]; }

    function _removeOpen(uint256 index) private {
        uint256 last = openIds.length - 1;
        if (index != last) {
            uint256 movedId = openIds[last];
            openIds[index] = movedId;
            vaults[movedId].openIndex = index;
        }
        openIds.pop();
    }
}
