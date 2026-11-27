# PRD: Buyback-Wallet Raffle Token (v0.1)

## 1. Overview
Fees on buys and sells fund automated buybacks. Bought-back tokens are split into protocol-controlled prize vaults. Eligible real holders who keep a minimum balance for a minimum duration enter a periodic raffle; each draw awards one prize vault (all its tokens) to a randomly selected entrant. Prize size scales with price and volume.

## 2. Goals / Non-goals
**Goals:** reward holding with a transparent, provably fair raffle; fund prizes automatically from trading activity; make every draw auditable on-chain.
**Non-goals:** guaranteeing returns or price appreciation; counting protocol vaults as community holders.

## 3. Users
Holders/traders, the project team, and auditors/observers who verify fairness and labeling.

## 4. Mechanics
1. **Fee + buyback:** a fee (start 3-5%, capped in code) on each buy/sell accumulates; above a threshold the engine buys tokens (see ADR-001).
2. **Prize vaults:** each buyback creates one vault record in a single `PrizeVault` contract (not thousands of wallets).
3. **Eligibility:** minimum balance held for minimum duration (default 7 days). Selling below the minimum resets the timer. Excluded: protocol contracts, vaults, LP pools, team/deployer, exchange addresses.
4. **Sybil resistance:** entries weighted by balance (linear), so splitting across wallets gains nothing.
5. **Raffle:** scheduled draws (default weekly). Snapshot committed on-chain, randomness from a VRF, winner claims a randomly selected open vault with a Merkle proof. Unclaimed prizes return to the pool after a claim window (default 30 days).

## 5. Functional requirements
| ID | Requirement | Priority |
|----|-------------|----------|
| F1 | Fee collection on buys and sells | P0 |
| F2 | Threshold-triggered automated buyback | P0 |
| F3 | Labeled prize vault creation | P0 |
| F4 | Hold-time tracking per wallet | P0 |
| F5 | Verifiable random draw and payout | P0 |
| F6 | Public dashboard: vaults, entrants, winners | P1 |
| F7 | Parameter changes via timelock/multisig | P1 |
| F8 | Claim flow with expiry | P1 |
| F9 | Anti-sybil weighting | P1 |

## 6. Transparency / holder count integrity
Protocol-created vaults can inflate explorer "holder counts". All such addresses are publicly labeled; marketing and the dashboard report **real eligible holders** with protocol addresses excluded, shown beside the raw on-chain number.

## 7. Risks
Gambling/lottery law, securities law, financial promotion rules, MEV/sandwiching of buybacks, randomness manipulation, honeypot/rug perception from sell fees plus admin keys. See `COMPLIANCE.md`.

## 8. Success metrics
Share of supply held past the eligibility threshold; median hold duration vs. a comparable token; raffle participation and claim rates; real eligible holders vs. raw addresses; zero exploits.

## 9. Milestones
0 Legal review + tokenomics model → 1 Testnet contracts → 2 Audit → 3 Dashboard → 4 Mainnet launch with locked liquidity → 5 First draws and tuning.
