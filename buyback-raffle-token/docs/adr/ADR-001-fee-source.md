# ADR-001: Fee source  (RESOLVED, pending spike 1 confirmation)

**Decision:** creator fees from a launchpad or bonding curve (pump.fun or Meteora DBC), paid in SOL, received by a program-controlled account (PDA).

**Why:** fees arrive in the quote asset, so the buyback is a real buy, not a token round trip. No custom swap hook is needed.

**To verify in spike 1:** a PDA can receive the fees; no admin key can redirect them (pump.fun's fee-sharing config has an admin); behavior at graduation to an AMM; the platform's creator fee rate. Choose pump.fun vs Meteora DBC based on the results.

**Superseded options:** Uniswap v4 hook (EVM only); DAMM v2 quote-only pool (earlier plan, replaced by the creator-fee model).
