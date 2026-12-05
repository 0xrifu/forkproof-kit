# Uniswap v4 hook safety worked example

A filled ForkProof run for a bounded dynamic-fee hook in the shape of
Uniswap v4. It shows the path from scope freeze to filing gate for hook
builders, with local Foundry proof for each invariant.

## What the hook does

`BoundedFeeHook` enables only the `beforeSwap` permission. For
dynamic-fee pools it returns its current target fee from `beforeSwap`
with the v4 override flag set (`fee | 0x400000`), which is how v4
applies a hook-chosen LP fee. The target fee is set by the hook owner,
never exceeds the 1.00% cap, and changes are rate-limited. The hook
address is mined (CREATE2) so its low 14 flag bits encode exactly the
`beforeSwap` permission, as v4 hook deployment requires.

## Files

- `scope-freeze.md` — scope, known issues, and payout gates fixed before testing.
- `invariant-map.md` — actors, assets, and invariants that must hold.
- `hypothesis-ledger.md` — attacker actions with evidence needed and kill criteria.
- `filing-gate.md` — the seven filing questions answered with evidence handles.
- `src/BoundedFeeHook.sol` — the hook, with minimal local definitions of the v4 interface shapes.
- `test/BoundedFeeHook.t.sol` — invariant, revert, fee-path, and fuzz tests.

## What is proven, and what is not

Proven locally with `forge test` (10 tests, including a 256-run fuzz):
non-PoolManager callers revert with `NotPoolManager`, the returned fee
never exceeds the cap, fee updates flow through the `beforeSwap` return
value, static-fee pools get no override, and the deployed address flags
encode exactly the `beforeSwap` permission.

Not proven here: behavior against the real v4-core `PoolManager`. The
interface shapes (`IHooks`, `PoolKey`, `SwapParams`, deltas) are minimal
local definitions mirroring v4-core so the example stays self-contained;
v4-core is not vendored, and nothing here is deployed on mainnet or a
testnet. A production hook must be re-tested against v4-core itself.

Run: `forge test`
