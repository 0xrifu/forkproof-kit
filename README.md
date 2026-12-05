# ForkProof Kit

Open-source kit for smart-contract bug bounty and audit-contest researchers who want fewer dead ends and stronger reports.

## Promise

Turn a target into a verified finding or a clean no-finding closeout. The kit forces scope freeze, impact-first hypotheses, local fork proof, duplicate checks, and a closure ledger before a report is written.

## Included

- Scope freeze sheet
- Value-flow and invariant map
- Hypothesis ledger with kill criteria
- Foundry fork PoC skeleton
- 7-question filing gate
- Closure ledger for no-finding hunts
- Report template with severity rationale

## Related tools

- Scope Freeze Check: https://github.com/0xrifu/scope-freeze-check
- Researcher site: https://0xrifu.github.io/

## Guardrails

For authorized targets only. No mainnet exploitation. Model outputs are hypotheses until reproduced locally.

## Worked example

- [Ethereum worked example](examples/ethereum-worked-example/README.md)
- [Case study](case-studies/closing-hunts-without-inflating-severity.md)
- [Workshop outline](workshops/proof-first-research-outline.md)

## Templates

- [Scope freeze](templates/scope-freeze.md)
- [Invariant map](templates/invariant-map.md)
- [Hypothesis ledger](templates/hypothesis-ledger.md)
- [Filing gate](templates/filing-gate.md)
- [Closure ledger](templates/closure-ledger.md)
- [Report template](templates/report-template.md)
- [Foundry PoC skeleton](foundry/test/ForkProofPoC.t.sol)
