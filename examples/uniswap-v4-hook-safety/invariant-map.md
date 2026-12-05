# Invariant Map

## Actors

- PoolManager: the only caller allowed to invoke hook entry points.
- Hook owner: sets the target fee within the cap and rate limit.
- Swapper: trades through the pool and pays the returned fee.
- Liquidity provider: earns the fee the hook returns.
- Attacker: unprivileged account calling hook entry points directly.

## Assets

- Swap output reduced by the LP fee the hook returns.
- LP fee income, which must stay inside the promised bound.

## Invariants

1. Only the PoolManager may invoke hook entry points; every other caller reverts.
2. The fee returned from beforeSwap never exceeds the 1.00% cap.
3. Target-fee changes are owner-only, capped, and rate-limited.
4. The hook address flags encode exactly the beforeSwap permission.
5. Static-fee pools receive no fee override from the hook.
