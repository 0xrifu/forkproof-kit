# Proof-first research workshop

Audience: Ethereum security researchers and small audit teams.

## Outcomes

Participants leave with a filled scope freeze, an invariant map, a hypothesis ledger, and a filing-gate verdict for one target.

## Agenda

1. Freeze scope, known issues, and payout gates before testing.
2. Write invariants before chasing code paths.
3. Turn hypotheses into fork tests with kill criteria.
4. Prove impact locally before writing severity.
5. Run duplicate checks by root cause.
6. Close no-finding lanes with a closure ledger instead of inflated claims.

## Exercise

Use the Ethereum worked example in `examples/ethereum-worked-example/`, then repeat the same files on a fresh target.

## Adoption evidence to collect

- Completed participant scope-freeze notes
- Fork test outputs
- Filing-gate verdicts
- Feedback on missing fields or unclear steps

## 90-minute schedule

- 0–10 min: scope freeze and payout gates
- 10–25 min: invariant map
- 25–45 min: hypothesis ledger and kill criteria
- 45–65 min: fork proof exercise
- 65–80 min: filing gate and duplicate check
- 80–90 min: closure ledger and feedback

## Rubric

A participant output passes when scope is frozen, invariants are explicit, every hypothesis has a kill criterion, proof reproduces locally, severity cites prerequisites and asset impact, and remaining UNKNOWNs are named.
