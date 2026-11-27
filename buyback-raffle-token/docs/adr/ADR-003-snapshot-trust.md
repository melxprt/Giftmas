# ADR-003: Snapshot trust model  (OPEN)

The indexer operator builds the eligible-holder snapshot. Options to reduce trust:
1. Operator posts root, public can verify off-chain (baseline in scaffold).
2. Add a challenge window where anyone can post a fraud proof or a competing root with a bond.
3. Fully on-chain accumulator in the token (checkpointed hold weights). Higher gas, minimal trust.

Pick based on prize sizes: the larger the prizes, the more on-chain trust is worth the gas.
