# Test log

UAT-style scenarios run before shipping (Dec 18, 2026).

| # | Scenario | Expected | Result |
|---|---|---|---|
| 1 | `python load_raw.py` then `dbt build` on a fresh copy of the repo | Raw tables load; all models build; all tests pass | Pass: 74 of 74 (2 seeds, 20 models, 52 tests) |
| 2 | Denominator rebuilt from raw tables (`02_checks.sql` #1) | Same count as `int_diabetic_patients` | Pass: 311 = 311 |
| 3 | A1c testing rebuilt from raw observations (#2) | Same as `fct_a1c_measure` | Pass: 293 = 293 |
| 4 | Care-gap list vs members with any gap (#3) | Equal | Pass: 81 = 81 |
| 5 | Claims balance: billed = insurer paid + patient paid + adjusted | 0 difference on every claim | Pass (dbt test `assert_claim_payments_balance`) |
| 6 | Simulated denials: rate near 9% and every denial has a reason | 7-11%, 0 without a reason | **Failed first run:** 3 denials had no reason. Cause: float rounding left tiny gaps between the reason ranges. Fix: build each range's start and end with rounded running sums. Retest: pass (8.84%, 0 without a reason) |
| 7 | Every number in the README, charts and workflows | Matches the mart tables | Pass |
