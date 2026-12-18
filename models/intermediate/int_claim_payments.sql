-- One row per claim: what was billed and who paid it.
-- Synthea payment methods: ECHECK = insurer payment; CASH, CC, CHECK and COPAY = patient payment
-- (checked: claims with no insurer only have CASH, CC and CHECK payments).
-- Synthea models no contractual adjustments, so adjusted is 0 on every claim.
with tx as (
    select
        claim_id,
        sum(case when transaction_type = 'CHARGE' then amount else 0 end)                                    as billed,
        sum(case when transaction_type = 'PAYMENT' and payment_method = 'ECHECK' then payments else 0 end)   as payer_paid,
        sum(case when transaction_type = 'PAYMENT' and payment_method <> 'ECHECK' then payments else 0 end)  as patient_paid,
        sum(adjustments)                                                                                     as adjusted
    from {{ ref('stg_claim_transactions') }}
    group by 1
)

select
    c.claim_id,
    c.patient_id,
    c.encounter_id,
    c.service_at,
    year(c.service_at)                                                          as service_year,
    c.primary_payer_id,
    coalesce(p.payer_name, 'NO_INSURANCE')                                      as payer_name,
    tx.billed,
    tx.payer_paid,
    tx.patient_paid,
    tx.adjusted,
    c.outstanding_primary + c.outstanding_secondary                             as outstanding_insurer,
    c.outstanding_patient,
    c.outstanding_primary + c.outstanding_secondary + c.outstanding_patient     as outstanding_total,
    c.status_primary,
    c.status_patient
from {{ ref('stg_claims') }} c
join tx on tx.claim_id = c.claim_id
left join {{ ref('stg_payers') }} p on p.payer_id = c.primary_payer_id
