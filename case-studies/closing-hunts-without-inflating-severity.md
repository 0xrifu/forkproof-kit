# Closing hunts without inflating severity

A sanitized case study on separating proven impact from attractive mechanisms.

## Problem

Weak findings get dressed up as wins when coverage and limits stay vague. A mechanism can sound severe while its prerequisites, live exposure, or duplicate risk quietly cap the real impact.

## Method

1. Freeze official scope, known issues, and payout gates before testing.
2. Write invariants before chasing code paths.
3. Give every hypothesis an evidence requirement and a kill criterion.
4. Prove impact locally or on a fork before writing severity.
5. Compare root cause against prior audits and known issues.
6. Close lanes in a ledger that names remaining UNKNOWNs.

## Evidence discipline

- Prerequisites are stated explicitly because they deflate inflated severity.
- Attacker gain is separated from mechanism.
- Live exposure is measured, not assumed from code shape.
- A lane with a material UNKNOWN is partial, not clean.

## Result

The hunt closes honestly: filing-grade when impact is proven, closed when lanes are tested clean, and partial when material UNKNOWNs remain. Severity is written as prerequisites plus asset impact against the program table.
