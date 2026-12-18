-- One row per visit (encounter).
select
    "Id"                         as encounter_id,
    "PATIENT"                    as patient_id,
    "PAYER"                      as payer_id,
    "PROVIDER"                   as provider_id,
    "ORGANIZATION"               as organization_id,
    "ENCOUNTERCLASS"             as encounter_class,
    "START"::timestamp           as started_at,
    "STOP"::timestamp            as stopped_at,
    cast("CODE" as varchar)      as encounter_code,
    "DESCRIPTION"                as encounter_description,
    "TOTAL_CLAIM_COST"           as total_claim_cost,
    "PAYER_COVERAGE"             as payer_coverage
from {{ source('synthea', 'encounters') }}
