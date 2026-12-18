-- One row per measurement or lab result. VALUE is text in the raw data
-- (some results are words), so keep the text and add a numeric version.
select
    "PATIENT"                     as patient_id,
    "ENCOUNTER"                   as encounter_id,
    "DATE"::timestamp             as observed_at,
    "CATEGORY"                    as category,
    "CODE"                        as observation_code,
    "DESCRIPTION"                 as observation_description,
    "VALUE"                       as value_text,
    try_cast("VALUE" as double)   as value_numeric,
    "UNITS"                       as units
from {{ source('synthea', 'observations') }}
