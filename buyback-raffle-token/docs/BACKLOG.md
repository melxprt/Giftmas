# Backend backlog (ordered by spike priority)

## Phase 0: confirm
- [ ] Read `docs/PRD.md`; resolve the questions in section 11 that block spikes.
- [ ] Create the Anchor workspace in `programs/` (buyback, prize_vault, raffle).

## Phase 1: Spike 1 (fee collection) and Spike 5 (economics, in parallel)
- [ ] Launch a devnet test coin on pump.fun and/or Meteora DBC; trade it.
- [ ] Verify creator fees accrue in SOL on buys and sells; record fee rate.
- [ ] Verify a PDA can receive fees; check whether any admin key can redirect them.
- [ ] Verify behavior at graduation to an AMM.
- [ ] Simulation notebook: prize size per draw vs. volume, cadence (15 min, hourly, daily), per-draw costs.

## Phase 2: Spikes 2, 3, 4
- [ ] Buyback crank: claim, swap, fund prize wallet; slippage and sandwich tests; rollover below minimum.
- [ ] Indexer: owner-level aggregation, eligibility rules, 500+ scenario oracle tests, second implementation.
- [ ] Raffle: randomness provider (ADR-004), commit-before-request, Merkle proof payout, distribution test, 96 draws/day cost.

## Phase 3: go / no-go review

## Phase 4: full build
- [ ] Operator job, monitoring, dashboard, prize wallet registry.

## Phase 5: audit and legal review (mainnet gate in PRD section 9)
