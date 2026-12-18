-- One row per insurer (payer). NO_INSURANCE is Synthea's "self-pay" payer.
select
    "Id"          as payer_id,
    "NAME"        as payer_name,
    "OWNERSHIP"   as ownership
from {{ source('synthea', 'payers') }}
