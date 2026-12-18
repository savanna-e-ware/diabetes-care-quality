-- B7: accounts receivable aging. Money still owed on claims, by who owes it and how
-- many days have passed since the date of service (as of the day the data was generated).
with open_balances as (
    select claim_id, service_at, 'Insurer' as owed_by, outstanding_insurer as outstanding
    from {{ ref('int_claim_payments') }} where outstanding_insurer > 0
    union all
    select claim_id, service_at, 'Patient' as owed_by, outstanding_patient as outstanding
    from {{ ref('int_claim_payments') }} where outstanding_patient > 0
),

aged as (
    select
        *,
        date_diff('day', service_at::date, date '{{ var("as_of_date") }}')   as days_outstanding
    from open_balances
)

select
    owed_by,
    case
        when days_outstanding <= 30 then '0-30 days'
        when days_outstanding <= 60 then '31-60 days'
        when days_outstanding <= 90 then '61-90 days'
        else '90+ days'
    end                                  as age_bucket,
    count(*)                             as claims,
    round(sum(outstanding), 0)           as outstanding
from aged
group by 1, 2
order by 1, 2
