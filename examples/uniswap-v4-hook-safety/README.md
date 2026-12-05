# v4 Hook Safety Worked Example (draft asset)

A minimal proof-first example for Uniswap v4 hook builders:

- **Invariant map:** only PoolManager invokes callbacks; fee never exceeds cap; fee changes are rate-limited.
- **Fork-style proof:** Foundry tests assert each invariant and the revert paths.
- **Filing-gate note:** a hook finding is only filing-grade when an unprivileged caller can break an invariant with measurable LP/swapper impact.

Run: `forge test`
