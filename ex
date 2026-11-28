node_modules/
dist/
.env
contracts/out/
contracts/cache/
contracts/lib/
broadcast/
.DS_Store

# Buyback-Wallet Raffle Token

A Solana token whose creator fees (paid in SOL) fund automated buybacks. Each buyback funds a protocol-controlled **prize wallet**. Every 15 minutes, a wallet holding at least 1,000,000 tokens that has not sold since the previous draw can win one prize wallet at random.

> **Status:** pre-alpha scaffold. Nothing here is audited, tested on a live network, or legally reviewed.
> Read `docs/COMPLIANCE.md` before writing any launch or marketing material.

## Repo layout

```
docs/                 Product + engineering docs
  PRD.md              Product requirements
  ARCHITECTURE.md     System design, data flow, trust assumptions
  COMPLIANCE.md       Legal / regulatory / transparency requirements
  BACKLOG.md          Ordered backend task list (start here)
  adr/                Architecture decision records (open decisions)
legacy-evm-contracts/ EVM (Solidity/Foundry) scaffold, kept for reference only. The build is on Solana.
programs/             (to create) Anchor workspace: buyback, prize_vault, raffle
indexer/              TypeScript service: computes eligibility, builds raffle snapshots
.github/workflows/    CI (forge test, indexer tests)
```

## Quick start

```bash
# programs: create the Anchor workspace per docs/BACKLOG.md Phase 0

# indexer
cd ../indexer
npm install && npm test
```

## Start here (backend engineer)

1. Read `docs/ARCHITECTURE.md`, then the three ADRs in `docs/adr/`. Fee source (ADR-001) and chain (ADR-002) are decided; spike 1 confirms the fee path.
2. Work through `docs/BACKLOG.md` in order.
3. Anything marked `TODO(decision)` in legacy code points at an ADR; the EVM code is not the plan of record.

## Non-negotiables

- Protocol-created vaults are labeled and **never counted as holders** in any metric or marketing.
- Randomness must be verifiable; no team-controlled randomness.
- No admin function can move vault funds except through the raffle payout path.
- Get an independent audit and legal review before mainnet.

# --- Chain / RPC ---
RPC_URL=
CHAIN_ID=
# --- Deployment (use a hardware wallet / multisig for mainnet; never commit real keys) ---
DEPLOYER_PRIVATE_KEY=
ETHERSCAN_API_KEY=
# --- DEX / randomness (chain-specific, see docs/adr/ADR-001 and ADR-003) ---
DEX_ROUTER=
QUOTE_ASSET=
VRF_COORDINATOR=
VRF_KEY_HASH=
VRF_SUBSCRIPTION_ID=
# --- Indexer ---
TOKEN_ADDRESS=
RAFFLE_ADDRESS=
START_BLOCK=
DATABASE_URL=
