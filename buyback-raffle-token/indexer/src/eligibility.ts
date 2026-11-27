/**
 * Eligibility rules. MUST match BuybackToken._update exactly (share test vectors with the contract tests).
 *
 *  - Sender: if post-transfer balance < minHold, eligibleSince resets to 0.
 *  - Receiver: if post-transfer balance >= minHold and eligibleSince == 0, clock starts at the transfer time.
 *  - Excluded addresses are never tracked.
 */
export interface TransferEvent {
  from: string; // lowercase address, zero address for mints
  to: string;
  value: bigint;
  timestamp: number; // unix seconds
}

export interface WalletState {
  balance: bigint;
  eligibleSince: number; // 0 = not eligible-in-progress
}

export const ZERO = "0x0000000000000000000000000000000000000000";

export function applyTransfers(
  events: TransferEvent[],
  minHold: bigint,
  excluded: Set<string>,
  state: Map<string, WalletState> = new Map(),
): Map<string, WalletState> {
  const get = (a: string) => state.get(a) ?? { balance: 0n, eligibleSince: 0 };
  for (const e of events) {
    if (e.from !== ZERO) {
      const s = get(e.from);
      s.balance -= e.value;
      if (!excluded.has(e.from) && s.balance < minHold) s.eligibleSince = 0;
      state.set(e.from, s);
    }
    if (e.to !== ZERO) {
      const s = get(e.to);
      s.balance += e.value;
      if (!excluded.has(e.to) && s.balance >= minHold && s.eligibleSince === 0) s.eligibleSince = e.timestamp;
      state.set(e.to, s);
    }
  }
  return state;
}

export interface Entrant {
  account: string;
  weight: bigint;
}

/**
 * Entry weight = balance (linear), so splitting tokens across wallets gives no advantage.
 * A wallet qualifies if it has held >= minHold continuously for >= minHoldSeconds at snapshotTime.
 * TODO(decision): cap per-wallet weight to limit whale dominance? Document the choice publicly.
 */
export function buildEntrants(
  state: Map<string, WalletState>,
  excluded: Set<string>,
  snapshotTime: number,
  minHoldSeconds: number,
): Entrant[] {
  const out: Entrant[] = [];
  for (const [account, s] of state) {
    if (excluded.has(account)) continue;
    if (s.eligibleSince === 0) continue;
    if (snapshotTime - s.eligibleSince < minHoldSeconds) continue;
    if (s.balance <= 0n) continue;
    out.push({ account, weight: s.balance });
  }
  // Deterministic order so anyone recomputing gets the same tree.
  return out.sort((a, b) => (a.account < b.account ? -1 : 1));
}
