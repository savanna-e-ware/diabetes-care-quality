# Care-gap outreach workflow

*An illustrative workflow designed from the care-gap list in `fct_care_gaps`. The data is
synthetic, so the volumes are examples; the process is how a care team would work the list.*

## The list
`fct_care_gaps` has **81 of 311 members (26%)** with at least one open gap in 2025, one row per
member, sorted by priority:

| Priority | Gap | Members | Why this order |
|---|---|---|---|
| 1 | No A1c test this year | 18 | No test also fails control, kidney and usually eye exam (2.2 gaps each on average) |
| 2 | Latest A1c 8% or higher | 0 in this data | Needs a clinical follow-up, not just a reminder (see data notes) |
| 3 | No diabetic eye exam | 63 | Biggest single gap; needs a referral to an eye doctor |
| 4 | No kidney health evaluation | 0 left after priority 1 | Every member without one also had no A1c test |

## Who does what
| Step | Owner | What happens |
|---|---|---|
| 1. Refresh the list | Data analyst | Run `dbt build` on the 1st of each month; share `fct_care_gaps` as a work queue (no free-text clinical notes) |
| 2. Assign | Care-management supervisor | Split the queue by priority: priority 1 to care managers, priority 3 to an outreach coordinator |
| 3. Contact | Care manager / outreach coordinator | Priority 1: phone call to book a visit with the primary care provider and a lab order. Priority 3: text or letter with a list of in-network eye doctors, then a call after 2 weeks if no booking |
| 4. Log | Same person | Record attempt date, channel, outcome (reached, booked, declined, wrong number) in the care-management system |
| 5. Close | Data analyst | A gap closes automatically when the test or exam shows up in the data; the next refresh drops the member |
| 6. Escalate | Care-management supervisor | After 3 failed attempts, flag to the member's primary care provider |

## Measures (same format as Project A)
| Type | Measure | Target |
|---|---|---|
| Outcome | Eye exam rate and A1c testing rate for the year | Eye exams from 78.8% to 85% |
| Process | Share of priority 1 members reached within 30 days | 80% |
| Process | Share of open gaps closed within 90 days of first contact | 50% |
| Balancing | Care-manager hours per closed gap; member complaints about contact | No increase in complaints |

## Control plan
- **Run chart:** monthly eye exam and A1c testing rates, reviewed at the monthly quality meeting
- **Owner:** the care-management supervisor
- **Trigger:** if the 90-day closure rate drops below 40% for 2 months, review scripts and staffing

## What the data says about who to reach
Members with open gaps used less care: **12.7 claims per member vs 21.3** for members with no gaps,
and members with no A1c test averaged **3.3 visits vs 7.8**. They are less engaged with the
health system, so outreach should come from a person (phone first), not only a portal message.
