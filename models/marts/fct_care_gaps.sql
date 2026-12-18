-- B4: the outreach list. One row per member with at least one open care gap,
-- sorted so the most urgent gap comes first.
-- Priority: 1 no A1c test, 2 latest A1c 8% or higher, 3 no eye exam, 4 no kidney evaluation.
select
    outreach_priority,
    case outreach_priority
        when 1 then 'No A1c test this year'
        when 2 then 'Latest A1c 8% or higher'
        when 3 then 'No diabetic eye exam this year'
        when 4 then 'No kidney health evaluation this year'
    end                                                    as priority_reason,
    patient_id,
    first_name,
    last_name,
    age,
    gender,
    payer_name,
    last_visit_at,
    visits_in_year,
    latest_a1c_at,
    latest_a1c_value,
    open_gap_count,
    concat_ws(', ',
        case when gap_no_a1c_test      then 'A1c test' end,
        case when gap_a1c_uncontrolled then 'A1c control' end,
        case when gap_no_eye_exam      then 'eye exam' end,
        case when gap_no_kidney_eval   then 'kidney evaluation' end
    )                                                      as open_gaps,
    gap_no_a1c_test,
    gap_a1c_uncontrolled,
    gap_no_eye_exam,
    gap_no_kidney_eval
from {{ ref('int_member_quality_status') }}
where open_gap_count > 0
order by outreach_priority, open_gap_count desc, last_visit_at nulls first
