# Filing Gate

1. In scope at the exact commit/deployment? Yes — Vault.sol and Strategy.sol at the pinned commit.
2. Can an unprivileged attacker trigger it? Only H1/H2 reach this question; H3 dies at the role check.
3. Does it move, freeze, or misaccount real value? A filing-grade result must show asset movement or measurable misaccounting.
4. Is impact proven locally or on a fork? Required before filing; hypotheses stay hypotheses until reproduced.
5. Already known, audited, or accepted risk? Check by root cause against prior audits and known issues.
6. Severity matches the program table? Write severity as prerequisites plus asset impact, not model opinion.
7. Can a triager reproduce it from the report alone? The report must carry setup, commands, and expected output.
