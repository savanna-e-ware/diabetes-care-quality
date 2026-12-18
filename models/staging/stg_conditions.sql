-- One row per diagnosis recorded for a patient at a visit.
select
    "PATIENT"                    as patient_id,
    "ENCOUNTER"                  as encounter_id,
    "SYSTEM"                     as code_system,
    cast("CODE" as varchar)      as condition_code,
    "DESCRIPTION"                as condition_description,
    "START"                      as onset_date,
    "STOP"                       as resolved_date
from {{ source('synthea', 'conditions') }}
