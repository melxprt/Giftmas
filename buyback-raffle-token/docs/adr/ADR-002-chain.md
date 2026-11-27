# ADR-002: Target chain  (OPEN)

Criteria: gas cost of buybacks and draws, DEX/hook availability (ADR-001), VRF availability, tooling, regulator/exchange attitudes toward the chain.
Candidates: Base, Ethereum L2s, BNB Chain, Solana (would need a Rust/Anchor rewrite of `contracts/`; the indexer design carries over).
The scaffold assumes an EVM chain with Chainlink VRF.
