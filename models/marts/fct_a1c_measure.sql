-- B1-B3: HEDIS-style diabetes care rates for the measurement year, overall and by
-- age group and gender. Every rate uses all members in the denominator, so a member
-- with no A1c test counts as not controlled (as HEDIS does).
select
    case
        when grouping(age_group) = 0 then 'Age group'
        when grouping(gender) = 0    then 'Gender'
        else 'All members'
    end                                                        as breakdown,
    coalesce(age_group, gender, 'All')                         as segment,
    count(*)                                                   as members,
    sum(has_a1c_test::int)                                     as a1c_tested,
    round(100.0 * avg(has_a1c_test::int), 1)                   as a1c_testing_rate_pct,
    sum(a1c_controlled::int)                                   as a1c_controlled,
    round(100.0 * avg(a1c_controlled::int), 1)                 as a1c_control_rate_pct,
    round(100.0 * avg(a1c_poor_control::int), 1)               as a1c_poor_control_rate_pct,
    round(100.0 * avg(has_eye_exam::int), 1)                   as eye_exam_rate_pct,
    round(100.0 * avg(has_kidney_eval::int), 1)                as kidney_eval_rate_pct,
    round(100.0 * avg((open_gap_count = 0)::int), 1)           as all_care_complete_pct
from {{ ref('int_member_quality_status') }}
group by grouping sets ((), (age_group), (gender))
order by
    case breakdown when 'All members' then 1 when 'Age group' then 2 else 3 end,
    segment
