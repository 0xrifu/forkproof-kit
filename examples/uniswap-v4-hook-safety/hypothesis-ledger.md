# Hypothesis Ledger

| ID | Attacker action | Impact if true | Evidence needed | Kill criterion |
|---|---|---|---|---|
| H1 | Call beforeSwap directly as an unprivileged account | Drive hook state or fees without the PoolManager | Local test showing a non-PoolManager call succeeding | Call reverts with NotPoolManager |
| H2 | Push the returned fee above the cap via target-fee or swap-shape inputs | Swappers overpay beyond the promised bound | Fuzz run returning a fee above MAX_FEE | Fuzz holds the bound for every input |
| H3 | Change the target fee rapidly around a large swap | Fee manipulation inside one block window | Test showing two accepted changes inside the window | Second change reverts with RateLimited |
| H4 | Deploy the hook at an address with extra permission flags | PoolManager calls entry points the hook never intended | Address-flag check accepting extra bits | Flag check requires exactly the beforeSwap bit |
