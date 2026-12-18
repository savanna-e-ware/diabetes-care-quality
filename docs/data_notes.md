# Data notes and limitations

## Where the data comes from
All patients are synthetic, generated with [Synthea](https://github.com/synthetichealth/synthea)
on Dec 18, 2026 (Massachusetts, CSV export). No real people, so no PHI.

| Batch | How | Patients | In the 2025 denominator |
|---|---|---|---|
| `general` | 10 runs of 100 living patients, seeds 1-10 | 1,130 (incl. 130 deceased) | 56 |
| `diabetes_enrichment` | 9 runs of 30 adults aged 30-75 (seeds 101-109), kept only if they have type 2 diabetes (Synthea "keep module", `keep_t2d.json`) | 304 (incl. 34 deceased) | 255 |

**Why the enrichment batch:** the general sample had only 56 members in the denominator, too
few to break down by age and gender. A health plan's diabetes registry would only hold members
with diabetes anyway, so adding diabetic adults matches the business question. Prevalence
statistics should only use the `general` batch. Every raw row carries a `SOURCE_BATCH` column.

## What I checked before modelling (`analyses/01_profile.sql`)
- Ids are unique in patients, encounters and claims; every encounter, claim, observation and
  claim transaction links to a patient or claim (0 orphan rows).
- Data runs to Dec 18, 2026, so **2025 is the latest full measurement year**.
- Codes came from the data itself (code and description columns), not from memory:
  type 2 diabetes SNOMED 44054006, HbA1c LOINC 4548-4, eGFR LOINC 33914-3,
  urine albumin-creatinine ratio LOINC 14959-1, diabetic eye exam SNOMED 722161008 and 700070005.
  They live in `seeds/diabetes_value_set.csv`.

## Limitations (say these in interviews)
1. **A1c values are unrealistically low.** No member's latest 2025 A1c was 8% or higher (the
   highest is 7.7%), and across all patients and years only 1 test was over 9%. Real diabetic populations have a meaningful
   share above 9%, so in this data "uncontrolled" is empty and the control rate simply equals the
   testing rate. The model handles uncontrolled members correctly; the data just has none.
2. **Kidney evaluation always happens with the A1c test** in Synthea's care pathway, so the two
   rates are identical. In real data they differ.
3. **No adjustments or denials.** Every claim is fully paid by the insurer and/or the patient
   (billed = paid, checked by a dbt test). Real claims have contractual write-offs and denials,
   so denials are **simulated** (`int_claims_with_denials`) and labelled that way everywhere.
4. **A/R aging is thin.** Only 261 open balances ($86.5K), almost all 90+ days old, because
   Synthea leaves a few old balances open rather than modelling collections.
5. **HEDIS-style, not HEDIS.** No continuous-enrollment rule, exclusions (e.g. hospice), or
   hybrid chart review. Eye exam uses the measurement year only.
6. **Cost comparisons are descriptive.** Synthetic claims and small groups (18 members with no
   test) mean the cost figures show a pattern, not a real-world estimate.
