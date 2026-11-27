// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";

/// TODO: deploy order (circular deps):
///  1. BuybackToken
///  2. BuybackEngine(token, quote, threshold, owner)
///  3. Raffle needs the vault, vault needs engine + raffle addresses: precompute with CREATE2 or vm.computeCreateAddress.
///  4. engine.setVault(vault); raffle.setRandomnessProvider(vrf)
///  5. token.setExcluded(engine|vault|raffle|pair|deployer|team, true)
///  6. Transfer ownership to the multisig/timelock; lock liquidity.
contract Deploy is Script {
    function run() external {
        revert("TODO");
    }
}
