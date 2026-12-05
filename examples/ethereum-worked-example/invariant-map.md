# Invariant Map

## Actors

- Depositor: supplies assets and receives shares.
- Withdrawer: burns shares and receives assets.
- Strategist: moves idle assets into the strategy.
- Attacker: unprivileged account with flash-loan access.

## Invariants

1. Shares minted never exceed assets received at the current exchange rate.
2. A withdrawal never pays more than the burner's pro-rata share of total assets.
3. Strategy losses reduce share value for all holders equally.
4. Only the strategist role can move idle assets.
