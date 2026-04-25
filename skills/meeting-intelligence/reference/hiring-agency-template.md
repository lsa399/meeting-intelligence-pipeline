# Hiring — Agency Evaluation Template

Use for evaluating development agencies, dev shops, and outsourcing partners. Covers initial calls, technical deep-dives, and contract negotiations.

---

## Pre-Read (Internal)

```markdown
# [Agency Name] Evaluation — Pre-Read (Internal) — [Date]

## Meeting Details
**Date**: [Date/Time]
**Agency**: [Agency Name]
**Meeting Stage**: [Initial call / Technical deep-dive / Contract review / Follow-up]
**Our Attendees**: [Names and roles]
**Their Attendees**: [Names and titles — note who's sales vs. delivery]

## Vault Intelligence

### Agency Assessment History
[From Consultation Notes — agency evaluation sub-categories]

**Background (Portfolio):**
- [Client references mentioned]
- [Case studies with measurable outcomes]
- [Team size, years in business, specializations]

**Ideal Profile Match:**
- [Team composition assessment]
- [Delivery model observations]
- [PM style and communication cadence]

**Gaps/Concerns:**
| Concern | Source | Severity | Recommended Probe |
|---------|--------|----------|-------------------|
| [Red flag or gap] | [Which meeting/signal] | [High/Medium/Low] | [Question to clarify] |

**Goals/Motivation:**
- [Agency growth direction]
- [Partnership model preferences]
- [Long-term availability signals]

**Tech Stack:**
- [Technical capabilities demonstrated]
- [Infrastructure and DevOps maturity]
- [CI/CD and QA processes described]

### Agency Scorecard (10 Dimensions)
[Populate from vault data — mark unknowns]

| Dimension | Weight | Score (1-5) | Evidence | Status |
|-----------|--------|-------------|----------|--------|
| Technical Capability | 20% | [score or ?] | [evidence] | [Known/Unknown] |
| Relevant Portfolio | 15% | [score or ?] | [evidence] | [Known/Unknown] |
| Communication & PM | 15% | [score or ?] | [evidence] | [Known/Unknown] |
| Team Composition | 10% | [score or ?] | [evidence] | [Known/Unknown] |
| QA Process | 10% | [score or ?] | [evidence] | [Known/Unknown] |
| Pricing Fit | 10% | [score or ?] | [evidence] | [Known/Unknown] |
| Cultural Alignment | 5% | [score or ?] | [evidence] | [Known/Unknown] |
| Security & IP | 5% | [score or ?] | [evidence] | [Known/Unknown] |
| References | 5% | [score or ?] | [evidence] | [Known/Unknown] |
| Post-Launch Support | 5% | [score or ?] | [evidence] | [Known/Unknown] |

**Weighted Score**: [calculated or "Incomplete — [N]/10 dimensions assessed"]
**Scorecard Gaps**: [List Unknown dimensions to probe in this meeting]

### Historical Objections & Red Flags
[From Objections DB — concerns about this agency or agencies in general]
| Concern | Status | Response Strategy |
|---------|--------|-------------------|
| [Prior concern] | [resolved/unresolved] | [How to address] |

### Technical Requirements
[From Insights DB — technical/team insights]
- [Stack requirements for the project]
- [Architecture decisions that constrain agency choice]
- [Integration requirements]

### Comparison Data
[If other agencies evaluated — from Consultation Notes]
| Dimension | [Agency A] | [Agency B] | [This Agency] |
|-----------|-----------|-----------|--------------|
| Pricing | [data] | [data] | [data or ?] |
| Team Size | [data] | [data] | [data or ?] |
| Timeline | [data] | [data] | [data or ?] |

> No vault data found for [section]. This is a first meeting — focus on broad evaluation across all 10 scorecard dimensions.

## Research Context
[Claude research — agency evaluation best practices]
- [Market rates for this type of engagement]
- [Common contract pitfalls]
- [Technical evaluation criteria for [stack]]

## Questions to Close Scorecard Gaps

### Priority 1: Unknown Dimensions
[For each Unknown scorecard dimension, 1-2 targeted questions]
1. [Question for dimension X]
2. [Question for dimension Y]

### Priority 2: Verification Questions
[For each scored dimension, verification probes]
1. [Verify claim about portfolio — ask for specific reference]
2. [Verify team allocation — who specifically would work on this]

### Red Flag Checklist
**Watch for sales-process red flags:**
- [ ] "Yes agency" — agrees to everything without pushback
- [ ] Bait-and-switch signals — seniors present, juniors would build
- [ ] Vague portfolio with no specific project details
- [ ] No named PM assigned to the project
- [ ] Dramatically low estimates without clear scope understanding
- [ ] Reluctant to share references

**Watch for contract red flags:**
- [ ] No IP transfer clause
- [ ] No exit clause or 100% upfront payment
- [ ] Pricing without role/rate breakdown
- [ ] No warranty period

**Watch for green flags:**
- [ ] Asks more questions than they answer
- [ ] Pushes back on unrealistic timelines
- [ ] Names specific team members with backgrounds
- [ ] Shows case studies with measurable outcomes
- [ ] Willing to do paid pilot
- [ ] Transparent cost breakdown by role
```

---

## Agenda (External — Shared with Agency)

```markdown
# [Project Name] — Agency Discussion — [Date]

## Meeting Details
**Date**: [Date/Time]
**Duration**: [Duration]
**Attendees**: [All names and roles]

## Objective
[Framed as mutual evaluation — what both sides will learn]

## Agenda

**1. Introductions & Context** (5 min)
- Team introductions
- Brief project overview

**2. [Agency Capabilities Discussion]** ([time] min)
- [Focused on scorecard gaps — framed as learning about their approach]
- Relevant project experience
- Team and process overview

**3. [Technical Discussion]** ([time] min)
- [Architecture and stack alignment]
- [Development process and QA approach]

**4. [Engagement Model]** ([time] min)
- Pricing structure
- Team allocation
- Communication and PM process
- Timeline expectations

**5. Questions & Next Steps** (10 min)
- [Their questions about the project]
- Next steps in evaluation process

## Project Brief
[Condensed version of project requirements — enough for meaningful discussion]
- [Core deliverable]
- [Technical constraints]
- [Timeline expectations]
```

---

## Vault-Informed Agenda Shaping

| Vault Source | How It Shapes the Agenda |
|-------------|-------------------------|
| Scorecard gaps | Discussion weighted toward unknown dimensions |
| Prior concerns | Technical section probes areas of historical concern |
| Comparison data | Questions calibrated to differentiate from other agencies |
| Technical requirements | Architecture discussion focused on actual stack needs |
| Red flags from prior | Specific verification questions woven into conversation |

---

## Notion Placement

- **Parent**: Agency Topic page in Hiring area (Topics DB search by agency name)
- **Doc Type**: Prep (distinguishes from meeting-reporter's "Summary" pages)
- **Fallback**: Workspace root if agency Topic page not found
