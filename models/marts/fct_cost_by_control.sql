-- B5: paid claims per member in the measurement year, by A1c control status and by
-- whether the member has any open care gap. Members with no claims count as $0.
-- Synthetic data: compare the groups, don't read it as real-world cost.
with member_cost as (
    select
        m.patient_id,
        m.a1c_control_status,
        case when m.open_gap_count > 0 then 'Has an open care gap' else 'No open care gaps' end   as gap_status,
        count(c.claim_id)                                      as claims,
        coalesce(sum(c.billed), 0)                             as billed,
        coalesce(sum(c.payer_paid), 0)                         as payer_paid,
        coalesce(sum(c.payer_paid + c.patient_paid), 0)        as total_paid
    from {{ ref('int_member_quality_status') }} m
    left join {{ ref('int_diabetic_claims') }} c on c.patient_id = m.patient_id
    group by 1, 2, 3
)

select
    case when grouping(a1c_control_status) = 0 then 'A1c control' else 'Care gaps' end   as breakdown,
    coalesce(a1c_control_status, gap_status)                                         as segment,
    count(*)                                                                         as members,
    round(avg(claims), 1)                                                            as claims_per_member,
    round(avg(payer_paid), 0)                                                        as avg_payer_paid,
    round(median(payer_paid), 0)                                                     as median_payer_paid,
    round(avg(total_paid), 0)                                                        as avg_total_paid,
    round(sum(payer_paid), 0)                                                        as total_payer_paid
from member_cost
group by grouping sets ((a1c_control_status), (gap_status))
order by breakdown, segment
