-- One row per HbA1c test result, for any patient and any year.
select
    o.patient_id,
    o.encounter_id,
    o.observed_at,
    year(o.observed_at)        as test_year,
    o.value_numeric            as a1c_value,
    case
        when o.value_numeric < 7  then 'Under 7%'
        when o.value_numeric < 8  then '7 to 7.9%'
        when o.value_numeric <= 9 then '8 to 9%'
        else 'Over 9%'
    end                        as a1c_band
from {{ ref('stg_observations') }} o
join {{ ref('diabetes_value_set') }} v
    on v.code = o.observation_code
   and v.value_set = 'a1c_test'
where o.value_numeric is not null
