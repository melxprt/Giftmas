# Buyback-Wallet Raffle Token

A token where trading fees fund automated buybacks. Bought-back tokens are placed in protocol-controlled **prize vaults**. Real holders who keep a minimum balance for a minimum time are entered into a periodic raffle; each draw awards one prize vault to a random eligible holder.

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
contracts/            Solidity (Foundry)
  src/BuybackToken.sol    ERC-20 + hold-time tracking
  src/BuybackEngine.sol   Turns quote-asset fees into tokens, funds vaults
  src/PrizeVault.sol      Single contract holding all prize vaults
  src/Raffle.sol          Snapshot commit, verifiable randomness, claim
  src/interfaces/
  test/  script/
indexer/              TypeScript service: computes eligibility, builds raffle snapshots
.github/workflows/    CI (forge test, indexer tests)
```

## Quick start

```bash
# contracts
cd contracts
forge install OpenZeppelin/openzeppelin-contracts foundry-rs/forge-std
forge build && forge test

# indexer
cd ../indexer
npm install && npm test
```

## Start here (backend engineer)

1. Read `docs/ARCHITECTURE.md`, then the three ADRs in `docs/adr/`. The fee collection mechanism (ADR-001) is **undecided and blocks most contract work**.
2. Work through `docs/BACKLOG.md` in order.
3. Anything marked `TODO(decision)` in code points at an open ADR.

## Non-negotiables

- Protocol-created vaults are labeled and **never counted as holders** in any metric or marketing.
- Randomness must be verifiable (VRF); no team-controlled or block-derived randomness.
- No admin function can move vault funds except through the raffle payout path.
- Get an independent audit and legal review before mainnet.
