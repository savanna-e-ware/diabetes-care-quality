-- The simulated denial rate should stay near the 9% design (between 7% and 11%),
-- and every denied claim needs a reason code.
with t as (
    select
        avg(is_denied::int)                               as denial_rate,
        sum((is_denied and carc_code is null)::int)       as denied_without_reason
    from {{ ref('int_claims_with_denials') }}
)
select * from t
where denial_rate not between 0.07 and 0.11 or denied_without_reason > 0
