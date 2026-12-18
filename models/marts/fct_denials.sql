-- B8 (SIMULATED DENIALS): denial rate by reason and by payer, the dollars at stake,
-- and how much a front-end check (eligibility, complete information, prior authorization)
-- could prevent.
with by_reason as (
    select
        'Reason'                                                    as breakdown,
        denial_category || ' (' || carc_code || ')'                 as segment,
        front_end_preventable,
        count(*)                                                    as denied_claims,
        round(sum(billed), 0)                                       as billed_at_stake
    from {{ ref('int_claims_with_denials') }}
    where is_denied
    group by all
),

by_payer as (
    select
        'Payer'                                                     as breakdown,
        payer_name                                                  as segment,
        null                                                        as front_end_preventable,
        sum(is_denied::int)                                         as denied_claims,
        round(sum(case when is_denied then billed else 0 end), 0)   as billed_at_stake,
        count(*)                                                    as claims
    from {{ ref('int_claims_with_denials') }}
    group by all
),

totals as (
    select count(*) as all_claims, sum(is_denied::int) as all_denied
    from {{ ref('int_claims_with_denials') }}
)

select
    r.breakdown,
    r.segment,
    r.front_end_preventable,
    r.denied_claims,
    round(100.0 * r.denied_claims / t.all_claims, 2)   as denial_rate_pct,   -- share of all claims
    round(100.0 * r.denied_claims / t.all_denied, 1)   as share_of_denials_pct,
    r.billed_at_stake
from by_reason r cross join totals t

union all

select
    p.breakdown,
    p.segment,
    p.front_end_preventable,
    p.denied_claims,
    round(100.0 * p.denied_claims / p.claims, 2)       as denial_rate_pct,   -- share of that payer's claims
    round(100.0 * p.denied_claims / t.all_denied, 1)   as share_of_denials_pct,
    p.billed_at_stake
from by_payer p cross join totals t
order by breakdown desc, denied_claims desc
