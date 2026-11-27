import { describe, it, expect } from "vitest";
import { applyTransfers, buildEntrants, ZERO } from "../src/eligibility.js";
import { buildSnapshot } from "../src/snapshot.js";

const A = "0x00000000000000000000000000000000000000a1";
const B = "0x00000000000000000000000000000000000000b2";
const POOL = "0x00000000000000000000000000000000000000c3";
const DAY = 86400;

describe("eligibility", () => {
  it("starts the clock on buy and resets on selling below minimum", () => {
    const excluded = new Set([POOL]);
    const state = applyTransfers(
      [
        { from: ZERO, to: POOL, value: 1000n, timestamp: 0 },
        { from: POOL, to: A, value: 200n, timestamp: 100 },
        { from: A, to: POOL, value: 150n, timestamp: 200 }, // drops to 50 < 100
      ],
      100n,
      excluded,
    );
    expect(state.get(A)!.eligibleSince).toBe(0);
  });

  it("requires the full holding period", () => {
    const excluded = new Set([POOL]);
    const state = applyTransfers(
      [
        { from: ZERO, to: POOL, value: 1000n, timestamp: 0 },
        { from: POOL, to: A, value: 200n, timestamp: 0 },
        { from: POOL, to: B, value: 300n, timestamp: 5 * DAY },
      ],
      100n,
      excluded,
    );
    const entrants = buildEntrants(state, excluded, 7 * DAY, 7 * DAY);
    expect(entrants.map((e) => e.account)).toEqual([A]); // B held only 2 days
  });

  it("builds contiguous ticket ranges", () => {
    const snap = buildSnapshot([
      { account: A, weight: 200n },
      { account: B, weight: 300n },
    ]);
    expect(snap.totalWeight).toBe(500n);
    expect(snap.ranges[1].start).toBe(200n);
  });
});
