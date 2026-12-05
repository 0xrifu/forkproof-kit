# Filing Gate

1. In scope at the exact commit/deployment? Yes — BoundedFeeHook.sol at the pinned commit; the local interface-shape definitions are part of the example, not a separate target.
2. Can an unprivileged attacker trigger it? Only H1/H2 reach this question; H3 dies at the owner and rate-limit checks, H4 at deployment-time flag validation.
3. Does it move, freeze, or misaccount real value? A filing-grade result must show swapper overpayment or LP misaccounting beyond the promised fee bound.
4. Is impact proven locally or on a fork? Required before filing; here the proof is local Foundry tests against interface shapes, so a real filing still needs reproduction against v4-core.
5. Already known, audited, or accepted risk? Check by root cause against prior hook audits and known v4 hook pitfalls.
6. Severity matches the program table? Write severity as prerequisites plus asset impact, not model opinion.
7. Can a triager reproduce it from the report alone? The report must carry setup, commands, and expected output.
