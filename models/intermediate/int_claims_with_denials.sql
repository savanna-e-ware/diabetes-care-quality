-- SIMULATED DENIALS. Synthea has no denied claims, so about 9% of insured claims in the
-- measurement year get a made-up denial. hash(claim_id) makes it repeatable: every run
-- denies the same claims. A second hash picks the reason, weighted by the shares in
-- seeds/denial_reasons.csv.
{% set my = var('measurement_year') %}

with claims as (
    select *
    from {{ ref('int_claim_payments') }}
    where service_year = {{ my }}
      and payer_name <> 'NO_INSURANCE'
),

reason_ranges as (
    -- each reason gets a slice of 0-1 as wide as its share. round() keeps the slices
    -- touching exactly (float error had left gaps, so a few denials got no reason)
    select
        *,
        coalesce(round(sum(assumed_share_of_denials) over (order by carc_code rows between unbounded preceding and 1 preceding), 6), 0)  as cum_low,
        round(sum(assumed_share_of_denials) over (order by carc_code rows unbounded preceding), 6)                                         as cum_high
    from {{ ref('denial_reasons') }}
),

flagged as (
    select
        *,
        hash(claim_id) % 100 < 9                          as is_denied,
        (hash(claim_id || '-reason') % 1000) / 1000.0     as reason_draw
    from claims
)

select
    f.claim_id,
    f.patient_id,
    f.service_at,
    f.payer_name,
    f.billed,
    f.is_denied,
    r.carc_code,
    r.category             as denial_category,
    r.front_end_preventable
from flagged f
left join reason_ranges r
    on f.is_denied
   and f.reason_draw >= r.cum_low
   and f.reason_draw <  r.cum_high
