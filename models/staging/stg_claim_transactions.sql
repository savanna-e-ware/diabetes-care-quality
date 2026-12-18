-- One row per line on a claim: a CHARGE, a PAYMENT, or a TRANSFER of the balance
-- between payers and the patient (TRANSFEROUT / TRANSFERIN).
select
    "ID"                          as transaction_id,
    "CLAIMID"                     as claim_id,
    "CHARGEID"                    as charge_id,
    "PATIENTID"                   as patient_id,
    "TYPE"                        as transaction_type,
    "METHOD"                      as payment_method,
    coalesce("AMOUNT", 0)         as amount,
    coalesce("PAYMENTS", 0)       as payments,
    coalesce("ADJUSTMENTS", 0)    as adjustments,
    "TRANSFERTYPE"                as transfer_type,
    "FROMDATE"::timestamp         as from_at,
    "PROCEDURECODE"               as procedure_code
from {{ source('synthea', 'claims_transactions') }}
