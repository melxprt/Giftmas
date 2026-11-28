> **Note:** this file describes the earlier EVM design. The plan of record is `docs/PRD.md` section 4 (Solana). The Merkle-range raffle idea and trust boundaries below still apply.

# Architecture

## Components
| Component | Where | Responsibility |
|-----------|-------|----------------|
| `BuybackToken` | on-chain | ERC-20. Tracks `eligibleSince` per wallet on every transfer. Holds exclusion lists. |
| Fee source | on-chain (**ADR-001**) | Collects the fee on buys/sells and forwards it to the engine. |
| `BuybackEngine` | on-chain | Receives quote-asset fees; above a threshold, buys the token on the DEX and deposits it into the vault contract. |
| `PrizeVault` | on-chain | Single contract holding every prize vault (id, amount, status). Pays out only on the raffle's instruction. |
| `Raffle` | on-chain | Accepts a snapshot (Merkle root + total weight), requests VRF randomness, records the winning ticket and vault, verifies claims. |
| Indexer | off-chain (TS) | Replays token events, computes eligible wallets and weights, builds the snapshot tree, serves dashboard data. |
| Dashboard | off-chain | Shows vaults, real vs. raw holders, entrants, past winners. |

## Data flow
```
trade on DEX --fee--> BuybackEngine --buy--> PrizeVault (new vault id)
                                                  ^
Indexer: token Transfer events -> eligible set -> Merkle tree (leaf = account,start,end)
   |                                                   |
   +--- operator posts root + totalWeight ---> Raffle.commitSnapshot
Raffle.requestDraw -> VRF -> fulfill: ticket = rand % totalWeight, vaultIndex from open vaults
Winner: Raffle.claim(account,start,end,proof) -> PrizeVault.payout(vaultId, account)
```

## Why a Merkle snapshot instead of on-chain entrant lists
Enumerating eligible holders on-chain is gas-prohibitive. The indexer computes weights off-chain and commits a root; each entrant owns a ticket range `[start, end)`. The VRF picks a ticket; the winner proves their range contains it. Anyone can recompute the tree from public chain data to audit the operator.

**Trust assumption:** the snapshot operator could omit or inflate entrants. Mitigations: publish the snapshot file (IPFS), open-source the indexer, commit the root *before* requesting randomness, and add a challenge window (see ADR-003 follow-ups).

## Trust boundaries
- Team keys: may set parameters within hard caps (timelock + multisig). May **not** move vault funds.
- Operator role: may post snapshots only.
- Randomness: VRF coordinator only.
