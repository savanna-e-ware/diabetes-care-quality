-- One row per procedure done at a visit (used here for diabetic eye exams).
select
    "PATIENT"                    as patient_id,
    "ENCOUNTER"                  as encounter_id,
    "START"::timestamp           as performed_at,
    cast("CODE" as varchar)      as procedure_code,
    "DESCRIPTION"                as procedure_description
from {{ source('synthea', 'procedures') }}
