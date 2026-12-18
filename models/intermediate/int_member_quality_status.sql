-- One row per member in the denominator, with each care component for the measurement year:
-- A1c test and latest result, kidney health evaluation (eGFR + urine albumin-creatinine ratio),
-- and diabetic eye exam. Then the open care gaps and an outreach priority.
{% set my = var('measurement_year') %}

with a1c as (
    select
        patient_id,
        count(*)                          as a1c_tests_in_year,
        max(observed_at)                  as latest_a1c_at,
        arg_max(a1c_value, observed_at)   as latest_a1c_value
    from {{ ref('int_a1c_tests') }}
    where test_year = {{ my }}
    group by 1
),

kidney as (
    select
        o.patient_id,
        max(case when v.value_set = 'egfr_test' then o.observed_at end)  as latest_egfr_at,
        max(case when v.value_set = 'uacr_test' then o.observed_at end)  as latest_uacr_at
    from {{ ref('stg_observations') }} o
    join {{ ref('diabetes_value_set') }} v
        on v.code = o.observation_code
       and v.value_set in ('egfr_test', 'uacr_test')
    where year(o.observed_at) = {{ my }}
    group by 1
),

eye as (
    select
        pr.patient_id,
        max(pr.performed_at) as latest_eye_exam_at
    from {{ ref('stg_procedures') }} pr
    join {{ ref('diabetes_value_set') }} v
        on v.code = pr.procedure_code
       and v.value_set = 'eye_exam'
    where year(pr.performed_at) = {{ my }}
    group by 1
),

status as (
    select
        m.*,
        coalesce(a1c.a1c_tests_in_year, 0)                               as a1c_tests_in_year,
        a1c.latest_a1c_at,
        a1c.latest_a1c_value,
        a1c.patient_id is not null                                       as has_a1c_test,
        coalesce(a1c.latest_a1c_value < 8, false)                        as a1c_controlled,
        coalesce(a1c.latest_a1c_value > 9, true)                         as a1c_poor_control,  -- HEDIS counts "no test" as poor control
        kidney.latest_egfr_at is not null
            and kidney.latest_uacr_at is not null                        as has_kidney_eval,
        eye.latest_eye_exam_at,
        eye.latest_eye_exam_at is not null                               as has_eye_exam
    from {{ ref('int_diabetic_patients') }} m
    left join a1c    on a1c.patient_id = m.patient_id
    left join kidney on kidney.patient_id = m.patient_id
    left join eye    on eye.patient_id = m.patient_id
)

select
    *,
    case
        when not has_a1c_test then 'No test'
        when a1c_controlled   then 'Controlled (under 8%)'
        else 'Uncontrolled (8% or higher)'
    end                                                                  as a1c_control_status,
    not has_a1c_test                                                     as gap_no_a1c_test,
    has_a1c_test and not a1c_controlled                                  as gap_a1c_uncontrolled,
    not has_eye_exam                                                     as gap_no_eye_exam,
    not has_kidney_eval                                                  as gap_no_kidney_eval,
    (not has_a1c_test)::int
      + (has_a1c_test and not a1c_controlled)::int
      + (not has_eye_exam)::int
      + (not has_kidney_eval)::int                                       as open_gap_count,
    case
        when not has_a1c_test                     then 1
        when has_a1c_test and not a1c_controlled  then 2
        when not has_eye_exam                     then 3
        when not has_kidney_eval                  then 4
    end                                                                  as outreach_priority
from status
