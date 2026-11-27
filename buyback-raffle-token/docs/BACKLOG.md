# Backend backlog (ordered)

## Phase 0: decisions (blocking)
- [ ] Resolve ADR-001 (fee source), ADR-002 (chain), ADR-003 (snapshot trust model).
- [ ] Legal review outcome recorded in `docs/COMPLIANCE.md`.
- [ ] Tokenomics sheet: supply, fee %, buyback threshold, expected prize sizes at 3 market-cap scenarios.

## Phase 1: contracts
- [ ] `BuybackToken`: finish exclusions, add tests for `eligibleSince` reset rules (buy, sell, transfer, partial sell).
- [ ] Fee source per ADR-001, with hard-coded fee cap and tests.
- [ ] `BuybackEngine`: router integration, slippage limit, min-threshold trigger, access control; fork-test against a real DEX.
- [ ] `PrizeVault`: lifecycle tests (open -> won -> claimed / expired), swap-and-pop correctness, reentrancy.
- [ ] `Raffle`: VRF integration (real coordinator), snapshot commit before request, claim-window expiry.
- [ ] Invariant tests: vault balance == sum of open vaults; no path moves funds except `payout`.
- [ ] Deploy scripts + verification; testnet deployment.

## Phase 2: indexer
- [ ] Event ingestion with reorg handling and persistent storage (Postgres).
- [ ] Eligibility computation matching the contract rules exactly (shared test vectors).
- [ ] Snapshot builder: weights, ticket ranges, Merkle tree, JSON export, IPFS pin.
- [ ] API: vaults, entrants, proofs by address, real vs raw holder counts.
- [ ] Operator job: build snapshot -> commit root -> request draw.

## Phase 3: hardening
- [ ] Static analysis (Slither), fuzzing, then external audit.
- [ ] Monitoring/alerts: failed buybacks, stuck draws, VRF funding.
- [ ] Multisig + timelock setup, key management runbook.
