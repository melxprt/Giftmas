// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IPrizeVault {
    enum Status { None, Open, Claimed, Expired }

    event VaultCreated(uint256 indexed id, uint256 amount);
    event VaultPaidOut(uint256 indexed id, address indexed to, uint256 amount);
    event VaultExpired(uint256 indexed id);

    function createVault(uint256 amount) external returns (uint256 id);
    function payout(uint256 id, address to) external;
    function openVaultCount() external view returns (uint256);
    function openVaultAt(uint256 index) external view returns (uint256 id);
}
