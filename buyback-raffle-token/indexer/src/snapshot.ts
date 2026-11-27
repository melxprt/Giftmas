import { StandardMerkleTree } from "@openzeppelin/merkle-tree";
import type { Entrant } from "./eligibility.js";

/**
 * Leaf = (address account, uint256 start, uint256 end). Matches Raffle.claim:
 *   keccak256(bytes.concat(keccak256(abi.encode(account, start, end))))
 */
export interface Snapshot {
  root: `0x${string}`;
  totalWeight: bigint;
  ranges: { account: string; start: bigint; end: bigint }[];
  tree: ReturnType<typeof StandardMerkleTree.of>;
}

export function buildSnapshot(entrants: Entrant[]): Snapshot {
  if (entrants.length === 0) throw new Error("no eligible entrants");
  let cursor = 0n;
  const ranges = entrants.map((e) => {
    const start = cursor;
    cursor += e.weight;
    return { account: e.account, start, end: cursor };
  });
  const tree = StandardMerkleTree.of(
    ranges.map((r) => [r.account, r.start.toString(), r.end.toString()]),
    ["address", "uint256", "uint256"],
  );
  return { root: tree.root as `0x${string}`, totalWeight: cursor, ranges, tree };
}

export function proofFor(snapshot: Snapshot, account: string) {
  for (const [i, v] of snapshot.tree.entries()) {
    if ((v[0] as string).toLowerCase() === account.toLowerCase()) {
      return { leaf: v, proof: snapshot.tree.getProof(i) };
    }
  }
  return null;
}

/** Public-facing counts. Never show raw address count without this alongside it. */
export function holderMetrics(rawAddresses: number, entrants: Entrant[]) {
  return { rawAddresses, realEligibleHolders: entrants.length };
}
