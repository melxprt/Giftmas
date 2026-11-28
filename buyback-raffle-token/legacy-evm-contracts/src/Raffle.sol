// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MerkleProof} from "@openzeppelin/contracts/utils/cryptography/MerkleProof.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {IPrizeVault} from "./interfaces/IPrizeVault.sol";

/// @notice Weighted raffle over an off-chain snapshot. Each entrant owns a ticket range [start, end).
///         Flow: commitSnapshot -> requestDraw -> (VRF) fulfill -> winner claims with a Merkle proof.
/// @dev TODO(decision): ADR-003 (snapshot trust model). TODO: wire a real VRF consumer
///      (e.g. Chainlink VRF v2.5) in place of `_requestRandomness`.
contract Raffle is Ownable {
    IPrizeVault public immutable vault;
    address public operator; // may commit snapshots only
    address public randomnessProvider; // only address allowed to call fulfill (VRF coordinator/wrapper)

    enum Phase { Idle, SnapshotCommitted, AwaitingRandomness, Drawn, Settled }

    struct Draw {
        bytes32 root;
        uint256 totalWeight;
        uint256 winningTicket;
        uint256 vaultId;
        uint64 claimDeadline;
        Phase phase;
    }

    uint256 public drawCount;
    mapping(uint256 => Draw) public draws;
    uint64 public claimWindow = 30 days;

    event SnapshotCommitted(uint256 indexed drawId, bytes32 root, uint256 totalWeight);
    event DrawRequested(uint256 indexed drawId);
    event DrawFulfilled(uint256 indexed drawId, uint256 winningTicket, uint256 vaultId);
    event PrizeClaimed(uint256 indexed drawId, address indexed winner, uint256 vaultId);

    error NotOperator();
    error NotProvider();
    error WrongPhase();
    error NoOpenVaults();
    error EmptySnapshot();
    error BadProof();
    error ClaimExpired();

    constructor(IPrizeVault vault_, address operator_, address owner_) Ownable(owner_) {
        vault = vault_;
        operator = operator_;
    }

    function setRandomnessProvider(address p) external onlyOwner { randomnessProvider = p; }
    function setOperator(address o) external onlyOwner { operator = o; }

    function commitSnapshot(bytes32 root, uint256 totalWeight) external returns (uint256 drawId) {
        if (msg.sender != operator) revert NotOperator();
        if (totalWeight == 0) revert EmptySnapshot();
        drawId = ++drawCount;
        draws[drawId] = Draw(root, totalWeight, 0, 0, 0, Phase.SnapshotCommitted);
        emit SnapshotCommitted(drawId, root, totalWeight);
    }

    /// @dev Root is committed BEFORE randomness is requested, so the operator can't tailor entrants to the result.
    function requestDraw(uint256 drawId) external {
        Draw storage d = draws[drawId];
        if (d.phase != Phase.SnapshotCommitted) revert WrongPhase();
        if (vault.openVaultCount() == 0) revert NoOpenVaults();
        d.phase = Phase.AwaitingRandomness;
        _requestRandomness(drawId);
        emit DrawRequested(drawId);
    }

    function fulfill(uint256 drawId, uint256 randomWord) external {
        if (msg.sender != randomnessProvider) revert NotProvider();
        Draw storage d = draws[drawId];
        if (d.phase != Phase.AwaitingRandomness) revert WrongPhase();

        d.winningTicket = randomWord % d.totalWeight;
        // Independent bits for the vault choice.
        uint256 idx = (randomWord >> 128) % vault.openVaultCount();
        d.vaultId = vault.openVaultAt(idx);
        d.claimDeadline = uint64(block.timestamp) + claimWindow;
        d.phase = Phase.Drawn;
        emit DrawFulfilled(drawId, d.winningTicket, d.vaultId);
    }

    /// @notice Winner proves that their [start, end) range contains the winning ticket.
    function claim(uint256 drawId, address account, uint256 start, uint256 end, bytes32[] calldata proof) external {
        Draw storage d = draws[drawId];
        if (d.phase != Phase.Drawn) revert WrongPhase();
        if (block.timestamp > d.claimDeadline) revert ClaimExpired();
        if (d.winningTicket < start || d.winningTicket >= end) revert BadProof();

        bytes32 leaf = keccak256(bytes.concat(keccak256(abi.encode(account, start, end))));
        if (!MerkleProof.verify(proof, d.root, leaf)) revert BadProof();

        d.phase = Phase.Settled;
        vault.payout(d.vaultId, account);
        emit PrizeClaimed(drawId, account, d.vaultId);
    }

    function _requestRandomness(uint256 /*drawId*/) internal virtual {
        // TODO: call the VRF coordinator; its callback must call fulfill(drawId, word).
    }
}
