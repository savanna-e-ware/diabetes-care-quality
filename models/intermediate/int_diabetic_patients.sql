-- The measure's denominator: one row per member who, at the end of the measurement year,
-- is alive, aged 18-75 and has a type 2 diabetes diagnosis on or before that date.
-- HEDIS-style, not the official NCQA specification (no enrollment or exclusion rules).
{% set my = var('measurement_year') %}

with diabetes_dx as (
    select
        c.patient_id,
        min(c.onset_date) as first_diabetes_dx_date
    from {{ ref('stg_conditions') }} c
    join {{ ref('diabetes_value_set') }} v
        on v.code = c.condition_code
       and v.value_set = 'diabetes'
    where c.onset_date <= make_date({{ my }}, 12, 31)
    group by 1
),

visits_in_year as (
    select
        patient_id,
        count(*)                                 as visits_in_year,
        max(started_at)                          as last_visit_at,
        arg_max(payer_id, started_at)            as payer_id
    from {{ ref('stg_encounters') }}
    where year(started_at) = {{ my }}
    group by 1
)

select
    p.patient_id,
    p.first_name,
    p.last_name,
    case p.gender when 'F' then 'Female' when 'M' then 'Male' end      as gender,
    p.birth_date,
    date_diff('year', p.birth_date, make_date({{ my }}, 12, 31))        as age,   -- age on Dec 31
    case
        when date_diff('year', p.birth_date, make_date({{ my }}, 12, 31)) < 45 then '18-44'
        when date_diff('year', p.birth_date, make_date({{ my }}, 12, 31)) < 65 then '45-64'
        else '65-75'
    end                                                                 as age_group,
    p.city,
    p.source_batch,
    d.first_diabetes_dx_date,
    coalesce(v.visits_in_year, 0)                                       as visits_in_year,
    v.last_visit_at,
    coalesce(py.payer_name, 'NO_INSURANCE')                             as payer_name
from {{ ref('stg_patients') }} p
join diabetes_dx d on d.patient_id = p.patient_id
left join visits_in_year v on v.patient_id = p.patient_id
left join {{ ref('stg_payers') }} py on py.payer_id = v.payer_id
where (p.death_date is null or p.death_date > make_date({{ my }}, 12, 31))
  and date_diff('year', p.birth_date, make_date({{ my }}, 12, 31)) between 18 and 75
