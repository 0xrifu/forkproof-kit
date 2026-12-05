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

## Sanitized result patterns

Three recurring outcomes show why the gate matters:

1. **Duplicate root cause.** A strengthened finding still closed as duplicate because an earlier report covered the same root cause. Lesson: dedup by root cause, not surface similarity, before filing.
2. **Latent exposure.** A mechanism reproduced locally while live exposure measured zero. Lesson: severity follows proven prerequisites and live state, not code shape alone.
3. **Payout gate miss.** A technically valid lane stayed unfiled because deposit, KYC, or identity-document gates blocked payout. Lesson: freeze payout gates before testing, not after finding a bug.

Each pattern is recorded without unpatched target details. The evidence kept is the decision trail: scope, prerequisites, proof, duplicate check, and remaining UNKNOWNs.
