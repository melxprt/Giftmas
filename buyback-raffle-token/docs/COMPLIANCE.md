# Compliance and transparency requirements

Not legal advice. Get a lawyer with crypto and gambling experience in each target jurisdiction **before launch**.

## Open legal questions
1. **Lottery / gambling:** is a fee-funded prize draw a lottery where participants effectively pay (via fees)? Relevant in the UK (Gambling Act), many US states, and elsewhere. May require geoblocking, a licence, or a redesign (e.g. rewards by hold time rather than chance).
2. **Securities:** marketing that stresses profit from the team's buybacks and raffles can look like an investment contract (Howey test in the US).
3. **Promotions:** UK crypto promotions fall under FCA financial promotion rules.
4. **Tax:** winner and project reporting.

## Engineering-enforced transparency
- Every protocol-created address/vault is publicly labeled and listed in a registry file in this repo.
- Dashboard shows `raw_addresses` and `real_eligible_holders` side by side. No UI, doc, or social post may cite raw holder count alone.
- Contract source verified on the block explorer; admin powers documented; timelock on all parameter changes.
- Fee caps hard-coded in the contract (no function can exceed them).

## Prohibited
Marketing returns or price targets; implying vault addresses are independent holders; undisclosed fees; team-controlled randomness.
