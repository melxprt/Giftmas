# PRD: Solana Buyback Raffle Token, Build and Spike Plan

*Draft v0.3. Supersedes the EVM-oriented v0.1. Source of truth is the shared doc; keep this file in sync.*

## 1. Summary

A Solana token whose trading fees, collected in SOL as creator fees, fund automated buybacks. Each buyback funds a prize wallet. Every 15 minutes, a wallet holding at least 1,000,000 tokens that has not sold since the previous draw can win one prize wallet at random.

### What changed from v0.1
- **Chain:** Solana, not EVM. The Solidity scaffold is kept in `legacy-evm-contracts/` for reference only; the programs become Rust/Anchor.
- **Fee source:** creator fees from a launchpad or bonding curve (pump.fun or Meteora DBC), paid in SOL. This replaces the earlier standard DAMM v2 pool plan.
- **Raffle:** every 15 minutes; 1,000,000-token minimum; no sale since the previous draw.
- **Eligibility:** computed off-chain by the indexer. No transfer-hook path for on-chain hold tracking is planned.

## 2. Decisions Made

| Topic | Decision |
|-------|----------|
| Chain | Solana |
| Fee source | Creator fees from a launchpad or bonding curve (pump.fun or Meteora DBC, chosen in spike 1), paid in SOL |
| Backend developer | Strong Solana/Rust (Anchor) |
| Prize storage | A separate wallet per buyback, owned by the vault program and publicly labeled |
| Raffle | Every 15 minutes; 1,000,000 tokens not sold since the previous draw |
| Legal approach | Build spikes first; legal review is a hard gate before mainnet |
| Timeline | No deadline; correctness over speed |
| Spike priority | 1. Fee collection, 2. Hold-time eligibility, 3. Raffle fairness, 4. Prize economics |

## 3. Goals and Non-Goals

**Goals**
- Prove on devnet that creator fees can be collected in SOL and spent on buybacks with no team discretion.
- Prove eligibility is computed accurately and reproducibly from public chain data.
- Prove the raffle is verifiably fair and the payout path is the only way funds leave prize wallets.
- Establish whether prize sizes are motivating at realistic volumes, including at a 15-minute cadence.

**Non-goals (for now):** mainnet launch, marketing, any public sale, guarantees of price or returns, and counting prize wallets as community holders.

## 4. System Design

### 4.1 Components

| Component | Responsibility |
|-----------|----------------|
| Token and launchpad | Coin created and traded through the chosen launchpad. The platform sets the token program and trading rules; confirm in spike 1. |
| Fee recipient | A program-controlled account (PDA) set as creator or fee-sharing shareholder, so no team key touches fees. Spike 1 must prove this and that no admin key can redirect fees. |
| Buyback program | Permissionless crank each 15-minute cycle. Claims accrued SOL fees; above the minimum prize size, buys tokens and funds a new prize wallet; otherwise rolls fees over. |
| Prize vault program | Creates one prize wallet per buyback (a PDA-owned token account), publicly labeled. Pays out only when called by the raffle program. |
| Raffle program | Accepts a snapshot commitment (Merkle root + total tickets), requests verifiable randomness, records the winning ticket and prize wallet, verifies proofs and pays the winner. |
| Indexer (TypeScript) | Parses token account changes, aggregates by owner wallet, computes eligibility and tickets, builds the snapshot tree, serves dashboard data. |
| Operator job | Runs every 15 minutes: build snapshot, commit root, request draw, trigger payout. Needs monitoring and a secured key. |
| Dashboard | Prize wallets, raw addresses vs. real eligible holders, entrants, past winners, proofs. |

### 4.2 Data Flow
1. Traders trade the coin; creator fees accrue in SOL to the fee recipient (a program-controlled account).
2. Each 15-minute cycle, the crank claims accrued fees. Above the minimum prize size it buys tokens and funds a new prize wallet; otherwise the fees roll over.
3. The indexer builds the snapshot of eligible holders as of the cycle end and the operator commits its Merkle root on-chain.
4. The raffle requests randomness (after the root is committed, never before), then picks a winning ticket and one open prize wallet.
5. A crank verifies the winner's proof and pays the prize. The winner already holds tokens, so their account exists and no claim transaction is needed.

### 4.3 Eligibility Rules (indexer-enforced)
- Balance of at least 1,000,000 tokens at snapshot time, aggregated by **owner wallet** across all token accounts.
- No sale or transfer out since the previous draw's snapshot that took the wallet below 1,000,000. The exact definition of "selling" is an open question.
- Entry weight is one ticket per 1,000,000 tokens held, rounded down, so splitting across wallets gains nothing.
- Excluded: program-owned/PDA accounts, launchpad and pool accounts, prize wallets, team and deployer wallets, known exchange and custodial addresses.
- Use finalized commitment only.

## 5. Tokenomics

The raffle rules came from the project owner. Supply, fee rate and liquidity are still open; those rows are proposals.

| Parameter | Value | Status |
|-----------|-------|--------|
| Fee source | Creator fees from the launchpad, paid in SOL | Decided; confirm in spike 1 |
| Creator fee rate | Set by the platform | To confirm in spike 1 |
| Total supply | 1,000,000,000 | Proposed; platform may fix this |
| Minimum to enter | 1,000,000 tokens (0.1% of a 1B supply) | Decided |
| Hold rule | No sale since the previous draw | Decided; exact definition open |
| Draw cadence | Every 15 minutes | Decided; spike 5 compares hourly and daily |
| Entry weight | 1 ticket per 1,000,000 tokens, rounded down | Proposed |
| Buyback trigger | Each cycle, buy back if accrued fees exceed about 0.02 SOL, else roll over | Proposed; must exceed cost of a new prize wallet |
| Prize | One prize wallet per draw, chosen at random from open prize wallets | Decided |
| Prize storage | One PDA-owned token account per buyback, publicly labeled | Decided; see section 9 |
| Per-wallet cap | None initially | Decide after simulation |
| Initial liquidity | TBD | |

## 6. Spike Test Plan

Run in order, on devnet. Each spike has a pass condition and a fallback.

### Spike 1: Fee collection (priority 1)
**Question:** can creator fees accrue in SOL from buys and sells and be claimed by a program with no human key involved?
- Launch a test coin on the chosen platform (both list devnet deployments) and trade it from several test wallets.
- Confirm creator fees accrue in SOL on both buys and sells; record the fee as a share of volume.
- Confirm a program-controlled account (PDA) can receive the fees: on pump.fun as a fee-sharing shareholder (check whether payouts can be triggered by anyone), on Meteora DBC as the creator or partner fee claimant.
- Find out whether any admin key can later change who receives fees (pump.fun's fee-sharing config has an admin). If so, test whether it can be revoked or timelocked.
- Confirm what happens to fees when the coin graduates to an AMM, and that the crank can still reach them.
- Confirm no team-held key is in the claim path.

**Pass:** a program-controlled account receives the fees and no key can redirect them. **Fallback:** accept a multisig-held admin (more centralized, must be disclosed) or build our own pool or curve.

### Spike 2: Buyback execution
- Swap claimed SOL for the token; measure slippage; test sandwich exposure; add a price-sanity check.
- Test the threshold crank with permissionless callers and failed-transaction behavior.
- Record compute units and costs per buyback, including rent for a new prize wallet.

**Pass:** buybacks are not profitably exploitable at the minimum prize size, and costs are small relative to it.

### Spike 3: Hold-time eligibility (priority 2)
- Replay devnet history and compare against a hand-built oracle.
- Scenarios: multiple token accounts per owner, wallet-to-wallet transfers, closed and reopened accounts, routed swaps, PDA owners, partial sells, dips below the minimum.
- Independent recomputation by a second implementation or person.

**Pass:** 100% match across at least 500 scenarios; a second implementation reproduces the same snapshot root.

### Spike 4: Raffle fairness (priority 3)
- Integrate a verifiable randomness provider (compare Switchboard and ORAO; decide in ADR-004) and measure the cost of 96 draws a day.
- Enforce commit-root-before-request ordering.
- Run about 10,000 simulated draws to confirm win rates are proportional to tickets.
- Test valid proof, wrong range, double payout, and that no instruction other than the raffle payout can move funds out of a prize wallet.

**Pass:** statistically proportional outcomes and no unauthorized path out of a prize wallet.

### Spike 5: Prize economics (priority 4)
Can run in parallel; needs no chain.
- Simulate fees, prize sizes and prize wallets across daily volume and market cap scenarios on a 1B supply.
- Compare 15-minute draws against hourly and daily draws, showing prize per draw in USD.
- Include the cost of each draw: transactions, randomness, rent.

**Pass:** at realistic volumes, prizes are large enough to matter. If not, revisit cadence before building further.

## 7. Functional Requirements

| ID | Requirement | Priority |
|----|-------------|----------|
| F1 | Creator fee receipt by a program-controlled account | P0 |
| F2 | Permissionless 15-minute buyback crank with rollover | P0 |
| F3 | Prize vault program with payout restricted to the raffle | P0 |
| F4 | Indexer eligibility computation and snapshot builder | P0 |
| F5 | Raffle with verifiable randomness, Merkle proofs and automatic payout | P0 |
| F6 | Operator job with monitoring and alerts | P0 |
| F7 | Public dashboard with raw vs. real holder counts | P1 |
| F8 | Multisig control of any admin parameters, with timelock | P1 |

## 8. Non-Functional Requirements
- **Security:** independent audit before mainnet; static analysis and fuzzing in CI; no upgrade authority on mainnet, or a multisig with timelock and public disclosure.
- **Key management:** multisig for admin powers (for example Squads); hardware wallets; no keys in the repo.
- **Reliability:** redundant RPC providers; indexer reorg handling; idempotent operator jobs.
- **Auditability:** rules reproducible by a third party from public data; snapshot files published.

## 9. Transparency and Compliance
- Every prize wallet is a token account owned by the vault program (PDA) and listed in a public registry, so anyone can verify it is protocol-controlled.
- Explorers and trackers will count prize wallets as token holders. The dashboard and all communication report "real eligible holders" beside the raw count, and never present prize wallets as holders or community growth.
- Each prize wallet is closed after payout to reclaim rent and keep the raw count honest.
- No marketing of returns, price targets, or buyback-driven profit.

### Mainnet gate checklist (all required)
- [ ] Legal review covering lottery/gambling law, securities law, and financial promotions in target jurisdictions
- [ ] Decision on restricting jurisdictions or restructuring the raffle (e.g. rewards by hold time rather than chance)
- [ ] Independent audit completed and findings resolved
- [ ] Fee recipient and fee settings verified on devnet and re-checked before launch
- [ ] Upgrade authority burned or multisig/timelocked
- [ ] Public documentation of admin powers and protocol addresses

Building on devnet before legal review is reasonable; nothing launches or is promoted until the gate is cleared.

## 10. Risks

| Risk | Impact | Mitigation |
|------|--------|------------|
| Platform controls creator fees (rates, rules, sharing can change) | Fee source could shrink or change | Spike 1 reads the rules; track platform announcements |
| A PDA cannot receive fees, or an admin key can redirect them | Breaks the trustless fee path | Spike 1 first; fallbacks above |
| Prizes too small at a 15-minute cadence | Mechanic fails | Spike 5; minimum prize; rollover |
| Prize wallets inflate the holder count | Misleads buyers; reputational and legal | PDA ownership, public registry, dual counts |
| Frequent draws look like a gambling product | More legal exposure | Legal gate; possible slower cadence or redesign |
| Buyback sandwiching | Value leakage | Slippage limits, price check |
| Operator manipulates snapshot | Unfair draws | Commit-before-randomness, published snapshots, open source |
| Operator job fails | Missed draws | Monitoring, restartable jobs, rollover |
| Whale dominance or wallet splitting | Unfair odds | Tickets per 1,000,000 tokens; optional cap |

## 11. Open Questions
1. Which platform: pump.fun or Meteora DBC? (Spike 1)
2. Can a PDA receive creator fees, and can any admin key redirect them? (Spike 1)
3. What counts as "selling": any outbound transfer, or only dropping below 1,000,000 tokens?
4. Is a 15-minute cadence workable? (Spike 5)
5. Entry weight: one ticket per 1,000,000 tokens (proposed) or one flat entry per wallet?
6. Which randomness provider, and what do 96 draws a day cost? (Spike 4, ADR-004)
7. Who runs the operator job, and how is its key secured?
8. Minimum prize size, and what happens to rolled-over fees?
9. Final supply and initial liquidity.

## 12. Milestones (no dates)

| Phase | Scope |
|-------|-------|
| 0 | Confirm this PRD; update repo structure and ADRs |
| 1 | Spike 1 and Spike 5 (parallel) |
| 2 | Spikes 2, 3, 4 |
| 3 | Go / no-go review; finalize tokenomics |
| 4 | Full build and devnet beta |
| 5 | Audit and legal review |
| 6 | Mainnet gate review, then launch decision |
