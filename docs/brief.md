# Business brief: closing diabetes care gaps

*Fictional business scenario. All data is synthetic (Synthea); no real patients.*

## Who this is for
The quality and care-management lead at a health plan or value-based-care group that is
paid partly on HEDIS-style diabetes measures.

## Business question
Which members with diabetes are missing the care the quality measures track, what does
that population cost in claims, and how should the care team work the list to close the gaps?

## KPIs (measurement year 2025)
| KPI | Definition |
|---|---|
| A1c testing rate | Members with at least one HbA1c test in the year / all members in the denominator |
| A1c control rate | Members whose latest A1c in the year is under 8% / all members (no test = not controlled) |
| Eye exam rate | Members with a diabetic retinal eye exam in the year / all members |
| Kidney health evaluation rate | Members with both an eGFR and a urine albumin-creatinine ratio in the year / all members |
| Open care gaps | Members missing at least one of the above |
| Paid claims per member | Insurer-paid claims in the year, by A1c control and gap status |

**Denominator:** members alive and aged 18-75 on Dec 31, 2025 with a type 2 diabetes diagnosis
on or before that date. This is *HEDIS-style*: it follows the idea of NCQA's diabetes measures
but not the official specification (no enrollment, exclusion or hybrid-review rules).

## User stories
- As a **quality lead**, I want testing and control rates by age group and gender, so I can see where performance lags.
- As a **care manager**, I want one prioritized list of members with open gaps, with their last visit and payer, so I know who to call first.
- As a **finance partner**, I want paid claims per member by control status, so I can size what closing gaps is worth.
- As a **revenue-cycle lead** (add-on), I want payment mix, A/R aging and denial reasons by payer, so I can target front-end fixes.

## Out of scope
- Official HEDIS certification logic, exclusions and the hybrid (chart review) method
- Predictive risk models
- Real patient data or anything containing PHI
- Measuring whether outreach worked (the workflow says how it would be measured)
