-- One row per patient. Synthea adds digits to names (e.g. "Benjamin360"); strip them.
select
    "Id"                                              as patient_id,
    regexp_replace("FIRST", '[0-9]', '', 'g')         as first_name,
    regexp_replace("LAST", '[0-9]', '', 'g')          as last_name,
    "BIRTHDATE"                                       as birth_date,
    "DEATHDATE"                                       as death_date,
    "GENDER"                                          as gender,
    "CITY"                                            as city,
    "ZIP"                                             as zip,
    "SOURCE_BATCH"                                    as source_batch
from {{ source('synthea', 'patients') }}
