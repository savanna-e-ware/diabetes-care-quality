# Denial-prevention workflow

*The denials in this project are **SIMULATED**. Synthea claims include billed, paid and
outstanding amounts but no denials, so about 9% of insured 2025 claims were given a made-up
denial reason with a repeatable rule (see `int_claims_with_denials`). The workflow below is
illustrative.*

## What the (simulated) data shows
- **1,245 of 14,086** insured claims denied (8.8%), **$1.61M** billed at stake
- **70.7%** of denials (70.4% of the dollars) are reasons a front-end check can prevent:
  missing or wrong information (CO-16), coverage ended (CO-27) and no prior authorization (CO-197)
- Denial rates are similar across payers (8-10%), so the fix is in our own process, not one payer

## The process
| Step | Owner | What happens | Prevents |
|---|---|---|---|
| 1. Eligibility check at scheduling | Scheduler / front desk | Run a real-time eligibility check when the visit is booked and again 2 days before | CO-27 |
| 2. Prior authorization check | Referral / authorization coordinator | Check the payer's authorization list for the procedure; get the authorization before the visit | CO-197 |
| 3. Claim scrubber | Billing specialist | Edits catch missing fields, invalid codes and duplicates before submission | CO-16, CO-18 |
| 4. Denial work queue | Billing specialist | Denials sorted by dollars at stake and days left to file an appeal | CO-29 |
| 5. Correct and resubmit / appeal | Billing specialist; clinician for medical necessity | Fix and resubmit, or appeal with clinical notes | CO-50 |
| 6. Weekly review | Revenue-cycle lead | Top denial reasons and payers; feed fixes back to steps 1-3 | All |

## Measures (same format as Project A)
| Type | Measure | Target |
|---|---|---|
| Outcome | Denial rate (denied claims / submitted claims) | Under 5% |
| Process | Clean claim rate (claims paid on first submission) | Over 95% |
| Process | Share of visits with an eligibility check 2 days before | 98% |
| Balancing | Days in A/R; front-desk time per check-in | Days in A/R not rising |

## How this connects to real work
Front-end checks (eligibility, complete demographics, authorization) are where most avoidable
denials start, which is why steps 1-3 sit with scheduling and the front desk, not billing.
