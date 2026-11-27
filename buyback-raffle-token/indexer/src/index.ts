/**
 * TODO: indexer entrypoint.
 *  1. Ingest BuybackToken Transfer events from START_BLOCK (viem getLogs/watchEvent), handle reorgs, persist to Postgres.
 *  2. Maintain WalletState via applyTransfers.
 *  3. API (e.g. Fastify/Hono): /vaults, /entrants, /proof/:address, /metrics (raw vs real holders).
 *  4. Operator job: buildEntrants -> buildSnapshot -> pin JSON to IPFS -> Raffle.commitSnapshot -> Raffle.requestDraw.
 */
console.log("indexer scaffold: see docs/BACKLOG.md Phase 2");
