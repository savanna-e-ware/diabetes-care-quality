-- 02_checks.sql: queries that check the dbt models against the raw data.
-- Run after `dbt build` in the DuckDB UI. Each comment says what result to expect.

-- 1. Denominator rebuilt straight from raw tables should match int_diabetic_patients (311).
with dx as (
    select "PATIENT" as patient_id, min("START") as first_dx
    from raw.conditions where "CODE" = 44054006 group by 1
)
select count(*) as denominator_from_raw
from raw.patients p join dx on dx.patient_id = p."Id"
where dx.first_dx <= date '2025-12-31'
  and (p."DEATHDATE" is null or p."DEATHDATE" > date '2025-12-31')
  and date_diff('year', p."BIRTHDATE", date '2025-12-31') between 18 and 75;

-- 2. A1c testing rate rebuilt from raw observations should match fct_a1c_measure (293 tested).
select count(distinct o."PATIENT") as tested_from_raw
from raw.observations o
join int_diabetic_patients m on m.patient_id = o."PATIENT"
where o."CODE" = '4548-4' and year(o."DATE") = 2025;

-- 3. The care-gap list should equal members with any gap in int_member_quality_status (81).
select (select count(*) from fct_care_gaps) as list_rows,
       (select count(*) from int_member_quality_status where open_gap_count > 0) as members_with_gaps;

-- 4. Kidney evaluation and A1c testing happen together in Synthea: expect 0 members with one but not the other.
select count(*) from int_member_quality_status where has_kidney_eval <> has_a1c_test;

-- 5. Total paid in int_claim_payments should equal total billed (Synthea has no adjustments): expect 0.
select round(sum(billed) - sum(payer_paid + patient_paid + adjusted), 2) as difference from int_claim_payments;

-- 6. Simulated denial rate should be about 9%.
select round(100.0 * avg(is_denied::int), 2) as denial_rate_pct from int_claims_with_denials;
