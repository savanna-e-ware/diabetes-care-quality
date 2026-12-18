-- 01_profile.sql: first look at the Synthea data (Week 10)
-- Run in the DuckDB UI:  duckdb synthea.duckdb -ui   (tables are in the "raw" schema)
--
-- WHAT I FOUND (data generated Dec 18, 2026; all patients synthetic)
-- Two batches, marked in every raw table's SOURCE_BATCH column (see docs/data_notes.md):
--    general = 1,130 Massachusetts patients (130 deceased); diabetes_enrichment = 304 adults with type 2 diabetes.
-- Q1 Size (both batches): 1,434 patients, 89,100 encounters, 58,468 conditions,
--    1,293,270 observations, 174,043 claims, 1,927,782 claim transactions.
-- Q2 Grain (what one row means):
--    patients     = one person (Id is unique)
--    encounters   = one visit (Id is unique); ENCOUNTERCLASS says what kind (ambulatory, wellness, emergency...)
--    conditions   = one diagnosis recorded for a patient at an encounter (no Id column)
--    observations = one measurement or lab result (A1c is CODE '4548-4'; VALUE is text, cast it to a number)
--    claims       = one bill for one encounter (Id is unique; APPOINTMENTID = the encounter)
--    claims_transactions = one line on a claim: a charge, payment or transfer
-- Q3 Dates: histories go back to 1917 births; data runs up to Dec 18, 2026.
--    2026 is not finished, so 2025 is the latest full measurement year to use.
-- Q4 Links: every encounter, claim and observation joins to a patient or encounter (0 orphans).
--    patients.Id = encounters.PATIENT = conditions.PATIENT = observations.PATIENT = claims.PATIENTID
--    encounters.Id = conditions.ENCOUNTER = observations.ENCOUNTER = claims.APPOINTMENTID
--    claims.Id = claims_transactions.CLAIMID
-- Codes found: type 2 diabetes SNOMED 44054006 (382 patients ever), prediabetes 714628002 (618);
--    A1c LOINC 4548-4 (15,322 tests for 801 patients).

-- Q1 How many rows does each table have?
SELECT 'patients' AS tbl, COUNT(*) AS n_rows FROM raw.patients
UNION ALL SELECT 'encounters', COUNT(*) FROM raw.encounters
UNION ALL SELECT 'conditions', COUNT(*) FROM raw.conditions
UNION ALL SELECT 'observations', COUNT(*) FROM raw.observations
UNION ALL SELECT 'claims', COUNT(*) FROM raw.claims
UNION ALL SELECT 'claims_transactions', COUNT(*) FROM raw.claims_transactions;

-- Q2 Is the Id unique? (if n_rows = n_ids, one row = one thing)
SELECT COUNT(*) AS n_rows, COUNT(DISTINCT Id) AS n_ids FROM raw.patients;
SELECT COUNT(*) AS n_rows, COUNT(DISTINCT Id) AS n_ids FROM raw.encounters;
SELECT COUNT(*) AS n_rows, COUNT(DISTINCT Id) AS n_ids FROM raw.claims;

-- Q3 What dates does the data cover?
SELECT MIN(START), MAX(START) FROM raw.encounters;
SELECT MIN(DATE), MAX(DATE) FROM raw.observations;
SELECT MIN(SERVICEDATE), MAX(SERVICEDATE) FROM raw.claims;

-- Q4 Do the tables link? (each should return 0 = no orphan rows)
SELECT COUNT(*) FROM raw.encounters e LEFT JOIN raw.patients p ON e.PATIENT = p.Id WHERE p.Id IS NULL;
SELECT COUNT(*) FROM raw.claims c LEFT JOIN raw.patients p ON c.PATIENTID = p.Id WHERE p.Id IS NULL;
SELECT COUNT(*) FROM raw.claims c LEFT JOIN raw.encounters e ON c.APPOINTMENTID = e.Id WHERE e.Id IS NULL;
SELECT COUNT(*) FROM raw.claims_transactions t LEFT JOIN raw.claims c ON t.CLAIMID = c.Id WHERE c.Id IS NULL;

-- Peek ahead: diabetes codes and A1c tests in this data
SELECT CODE, DESCRIPTION, COUNT(DISTINCT PATIENT) AS patients
FROM raw.conditions
WHERE DESCRIPTION ILIKE '%diabet%'
GROUP BY ALL ORDER BY patients DESC;

SELECT YEAR(DATE) AS yr, COUNT(*) AS a1c_tests
FROM raw.observations WHERE CODE = '4548-4'
GROUP BY 1 ORDER BY 1 DESC;
