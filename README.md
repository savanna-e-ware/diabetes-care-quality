# Closing Diabetes Care Gaps: Quality Measures, Outreach and Claims

*Fictional business scenario. All data is synthetic (see below).*

**Question:** Which health-plan members with diabetes are missing the care that quality
measures track, what do they cost, and how should a care team work the list to close the gaps?

**Answer:** A1c testing is strong (94.2%), but **about 1 in 5 members (21%) had no diabetic eye
exam in 2025**, and women were least likely to get one. The outreach list holds **81 of 311
members (26%)**. They use much less care than members with no gaps, so the workflow leads with
phone outreach from a care manager.

**Tools:** SQL, dbt (dbt-duckdb), DuckDB, Synthea (synthetic EHR and claims data), Python (data loading), matplotlib

## The data (synthetic)
[Synthea](https://github.com/synthetichealth/synthea) simulates realistic patient records
(visits, diagnoses, lab results, procedures, insurance claims) for people who don't exist, so
there is no PHI. I generated 1,130 Massachusetts patients plus 304 extra adults with type 2
diabetes (Synthea's "keep" module), so the diabetes group was big enough to break down.
Data runs to Dec 2026, so **2025 is the measurement year**. Details and limitations:
[docs/data_notes.md](docs/data_notes.md).

## Approach
Raw CSVs are loaded into DuckDB (`load_raw.py`), then modelled in dbt in three layers:

- **Staging:** `stg_patients`, `stg_encounters`, `stg_conditions`, `stg_observations`, `stg_procedures`, `stg_claims`, `stg_claim_transactions`, `stg_payers`
- **Intermediate:** `int_diabetic_patients` (the measure's denominator), `int_a1c_tests`, `int_member_quality_status` (one row per member with every care component and gap), `int_claim_payments`, `int_diabetic_claims`, `int_claims_with_denials` (simulated)
- **Marts:** `fct_a1c_measure`, `fct_care_gaps`, `fct_cost_by_control`, `fct_claims_payment`, `fct_ar_aging`, `fct_denials`
- **Seeds:** `diabetes_value_set` (the codes, checked against the data) and `denial_reasons` (simulated)

The measures are **HEDIS-style**: they follow NCQA's diabetes measures (A1c testing and control,
eye exam, kidney health evaluation) for adults 18-75, but not the official specification.
74 dbt tests (`unique`, `not_null`, `accepted_values`, `relationships`, plus custom tests that
every claim balances and the denominator is aged 18-75) all pass.

![dbt lineage graph](images/lineage.png)

## Findings
1. **Eye exams are the biggest care gap.** 94.2% of members had an A1c test and a kidney
   evaluation, but only 78.8% had a diabetic eye exam.

   ![Care measures](images/care_measures.png)

2. **Women and younger adults lag.** 72.1% of women had an eye exam vs 84.2% of men, and
   adults 18-44 had the lowest A1c testing rate (87.6%).

   ![Eye exam by group](images/eye_exam_by_group.png)

3. **The members with gaps are the least engaged.** The outreach list (`fct_care_gaps`) has 81
   members: 18 with no A1c test (2.2 open gaps each on average) and 63 missing only the eye exam.
   Members with gaps had 12.7 claims each in 2025 vs 21.3 for members with no gaps, and members
   with no A1c test averaged 3.3 visits vs 7.8. Their average insurer-paid claims were lower too
   ($15,058 vs $18,094), so closing gaps will likely *add* near-term cost; the case for it rests on
   quality-measure performance and avoided complications, which one year of synthetic data can't show.

4. **A data-quality finding:** Synthea's A1c values are unrealistically low (no member's latest
   2025 result was 8% or higher), so the control rate equals the testing rate here. The model
   handles uncontrolled members; I flagged the limitation rather than inventing values.

## Outreach workflow
[docs/outreach_workflow.md](docs/outreach_workflow.md): who works the list (care managers for
missing A1c tests, an outreach coordinator for eye exams), how contacts are logged, how gaps close
on the next data refresh, and the measures and control plan (eye exam rate from 78.8% to 85%,
80% of priority members reached within 30 days, 50% of gaps closed within 90 days).

## Claims and denials
- **Who pays (`fct_claims_payment`, 2025):** Medicare and Medicaid paid about 97% of billed
  charges; commercial plans paid 53-80% and passed the rest to patients (patients paid 46.9% of
  Aetna-billed charges). Synthea doesn't model contractual adjustments, so billed = paid.
- **Denials are SIMULATED** (Synthea has none): about 9% of insured 2025 claims were given a
  denial reason with a repeatable hash rule. **70.7% of the 1,245 denials ($1.13M of $1.61M at
  stake) had reasons a front-end check could prevent** (missing information, ended coverage,
  no prior authorization). Process: [docs/denials_workflow.md](docs/denials_workflow.md).

  ![Denials by reason](images/denials_by_reason.png)

## How to run
```bash
python -m venv .venv && source .venv/bin/activate
pip install dbt-duckdb
# get the data: see synthea_config/generate_data.sh (or place Synthea CSVs in data/raw/general/)
python load_raw.py      # loads CSVs into synthea.duckdb (raw schema)
dbt build               # builds every model and runs every test
```
Explore the results with `duckdb synthea.duckdb -ui`; profiling and check queries are in `analyses/`.

## Documents
- [Business brief](docs/brief.md)
- [Data notes and limitations](docs/data_notes.md)
- [Outreach workflow](docs/outreach_workflow.md)
- [Denial-prevention workflow](docs/denials_workflow.md)
- [Test log](docs/test_log.md)
