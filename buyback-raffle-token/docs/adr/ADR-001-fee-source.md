# ADR-001: How are fees collected and turned into buybacks?  (OPEN, blocking)

**Problem.** A plain ERC-20 fee-on-transfer is taken in the *token*. Swapping those tokens to the quote asset and then buying tokens back is a round trip with no net buy pressure; it just churns the pool. A real buyback needs fees in the **quote asset**.

**Options**
1. **Uniswap v4 hook** that takes the fee in the quote currency on swaps. Cleanest for real buybacks; EVM chains with v4 only.
2. **Custom router/pool** the project controls. Flexible but fragments liquidity and aggregators may bypass it.
3. **Token-side fee, send fee tokens straight to vaults** (no swap). Simple and cheap, but it's a redistribution, not a buyback. Be honest about that in marketing.
4. **Fee in token, swap-and-rebuy.** Not recommended (see problem).

**Leaning:** Option 1 if the target chain supports it, otherwise Option 3 with accurate wording. Decide with ADR-002.

Also decide: do fees apply to transfers between wallets, or only DEX trades?
