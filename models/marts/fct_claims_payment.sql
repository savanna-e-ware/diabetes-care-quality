-- B6: for claims in the measurement year, what share of billed charges each payer paid,
-- adjusted or passed to the patient.
{% set my = var('measurement_year') %}
select
    payer_name,
    count(*)                                                       as claims,
    round(sum(billed), 0)                                          as billed,
    round(sum(payer_paid), 0)                                      as payer_paid,
    round(sum(patient_paid), 0)                                    as patient_paid,
    round(sum(adjusted), 0)                                        as adjusted,
    round(100.0 * sum(payer_paid)   / nullif(sum(billed), 0), 1)   as payer_paid_pct,
    round(100.0 * sum(patient_paid) / nullif(sum(billed), 0), 1)   as patient_paid_pct,
    round(100.0 * sum(adjusted)     / nullif(sum(billed), 0), 1)   as adjusted_pct
from {{ ref('int_claim_payments') }}
where service_year = {{ my }}
group by 1
order by billed desc
