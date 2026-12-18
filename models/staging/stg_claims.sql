-- One row per claim (bill). APPOINTMENTID is the encounter the claim is for.
-- Suffix 1 = primary insurer, 2 = secondary insurer, P = patient.
select
    "Id"                                   as claim_id,
    "PATIENTID"                            as patient_id,
    "APPOINTMENTID"                        as encounter_id,
    "PRIMARYPATIENTINSURANCEID"            as primary_payer_id,
    "SECONDARYPATIENTINSURANCEID"          as secondary_payer_id,
    "SERVICEDATE"::timestamp               as service_at,
    "STATUS1"                              as status_primary,
    "STATUS2"                              as status_secondary,
    "STATUSP"                              as status_patient,
    coalesce("OUTSTANDING1", 0)            as outstanding_primary,
    coalesce("OUTSTANDING2", 0)            as outstanding_secondary,
    coalesce("OUTSTANDINGP", 0)            as outstanding_patient,
    "LASTBILLEDDATE1"::timestamp           as last_billed_primary_at,
    "LASTBILLEDDATEP"::timestamp           as last_billed_patient_at
from {{ source('synthea', 'claims') }}
