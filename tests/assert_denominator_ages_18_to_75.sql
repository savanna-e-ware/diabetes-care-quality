-- Nobody outside ages 18-75 should be in the measure's denominator.
select patient_id, age
from {{ ref('int_diabetic_patients') }}
where age < 18 or age > 75
