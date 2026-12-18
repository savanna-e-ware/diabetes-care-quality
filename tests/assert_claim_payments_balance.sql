-- Every claim should balance: billed = insurer paid + patient paid + adjusted.
-- Returns the claims that don't (the test passes when it returns no rows).
select claim_id, billed, payer_paid, patient_paid, adjusted
from {{ ref('int_claim_payments') }}
where abs(billed - payer_paid - patient_paid - adjusted) > 0.01
