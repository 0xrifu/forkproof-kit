# Hypothesis Ledger

| ID | Attacker action | Impact if true | Evidence needed | Kill criterion |
|---|---|---|---|---|
| H1 | Deposit during a stale strategy report | Mint shares above true asset value | Fork test showing share inflation | Exchange rate uses fresh totalAssets |
| H2 | Withdraw after a strategy loss | Exit above pro-rata value | Fork test with loss applied before withdrawal | Loss is socialized before payout |
| H3 | Call strategy movement as an unprivileged account | Move vault assets without role | Fork test with role check removed in control | Role check reverts for non-strategist |
