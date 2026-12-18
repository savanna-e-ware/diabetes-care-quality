-- Claims in the measurement year for members in the diabetes denominator.
{% set my = var('measurement_year') %}
select
    cp.*,
    m.a1c_control_status,
    m.open_gap_count
from {{ ref('int_claim_payments') }} cp
join {{ ref('int_member_quality_status') }} m on m.patient_id = cp.patient_id
where cp.service_year = {{ my }}
