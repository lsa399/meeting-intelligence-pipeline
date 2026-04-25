# Template Selection & Meeting Type Detection

8-type detection algorithm aligned with meeting-processor's classification system. Determines which prep template to use and how to classify participants.

---

## Meeting Type Detection Algorithm

Run these checks in priority order. Stop at the first confident match.

### Priority 1: Client/Prospect Detection (Topics DB Lookup)

Search the Topics DB for attendee company names or individual names:

```
notion-search: { query: "<company_or_name>", data_source_url: "collection://{topics_data_source_id}" }
```

| Topics DB Status | Meeting Type | Template |
|-----------------|-------------|----------|
| `ACTIVE` | `client` | `reference/client-meeting-template.md` |
| `PROSPECT` | `prospect` | `reference/prospect-meeting-template.md` |
| `COMPLETED` | `client` (follow-up) | `reference/client-meeting-template.md` |
| `LOST` | `prospect` (re-engagement) | `reference/prospect-meeting-template.md` |
| Not found | Continue to Priority 2 | — |

### Priority 2: Title & Purpose Keywords

| Keywords in Title/Purpose | Meeting Type | Template |
|--------------------------|-------------|----------|
| "interview", "candidate", "technical screen", "culture fit" | `hiring-direct` | `reference/hiring-direct-template.md` |
| "agency", "dev shop", "outsource", "vendor", "dev team" | `hiring-agency` | `reference/hiring-agency-template.md` |
| "discovery", "consultation", "needs assessment", "initial call" | `consultation` | `reference/consultation-meeting-template.md` |
| "strategy", "roadmap", "planning session", "market analysis", "quarterly plan" | `strategy` | `reference/strategy-meeting-template.md` |
| "1:1", "one-on-one", "1-on-1", "check-in" + exactly 2 attendees | `1on1` | `reference/one-on-one-template.md` |
| "standup", "daily sync", "status update", "sprint review", "retro" | `internal` | `reference/internal-meeting-template.md` |

### Priority 3: Attendee Composition

| Composition | Meeting Type | Template |
|-------------|-------------|----------|
| All attendees are known team members | `internal` | `reference/internal-meeting-template.md` |
| Mix of team + external (unknown company) | Likely `prospect` or `consultation` | Ask user to confirm |
| Single external person + team | Could be `hiring-direct` or `consultation` | Ask user to confirm |

### Priority 4: Ambiguous — Ask User

If none of the above produce a confident match:

```
I couldn't determine the meeting type automatically. Which best describes this meeting?

1. **Client check-in** — Regular meeting with an existing client
2. **Prospect/sales** — Meeting with a potential new client
3. **Consultation** — Discovery or needs assessment session
4. **Hiring — Candidate** — Interview with an individual developer
5. **Hiring — Agency** — Evaluation of a development agency
6. **Internal** — Team or operational meeting
7. **Strategy** — Planning, roadmap, or market analysis
8. **1:1** — One-on-one with a team member or report
```

---

## Participant Classification

For each attendee, classify their role in the meeting:

| Role | Definition | Identification Signals |
|------|-----------|----------------------|
| **Decision Maker** | Has authority to approve budget, sign contracts, greenlight projects | C-suite title, "final say", budget owner |
| **Influencer** | Shapes the decision maker's opinion, provides expert input | Senior IC, technical lead, trusted advisor |
| **Champion** | Internal advocate for what you propose | Enthusiastic language in prior meetings, introduces you to others |
| **Evaluator** | Assesses technical fit, runs POCs, compares options | Engineering lead, architect, "let me test this" |
| **New Contact** | First interaction — role and influence unknown | No prior meeting history, new email domain |
| **Team Member** | Internal team — known role and responsibilities | Listed in team directory, regular attendee |

### Classification Sources

1. **Vault data** — Previous meeting notes mentioning this person's role/behavior
2. **Notion workspace** — Contact pages, CRM data, project team lists
3. **Title/company** — Job title inference (CEO = Decision Maker, CTO = Evaluator/Influencer)
4. **Meeting context** — Who called the meeting, who's optional vs required

### Classification Output Format

```markdown
### Participants

| Name | Company/Team | Role | Classification | Notes |
|------|-------------|------|----------------|-------|
| Jane Smith | Halo Foods | CTO | Evaluator / Decision Maker | Led technical evaluation in March meeting |
| Bob Lee | Halo Foods | VP Product | Influencer | New contact — first meeting |
| Jordan | Your Company | Founder | Team Member | (none) |
```

---

## Type-to-Template Mapping Summary

| Type | Template File | Vault Priority DBs | Key Prep Focus |
|------|--------------|-------------------|----------------|
| `client` | `client-meeting-template.md` | All 6 + Meetings + Tasks | Full relationship context |
| `prospect` | `prospect-meeting-template.md` | Consultation, Objections, Insights, Stories, Meetings | Discovery gaps, social proof |
| `consultation` | `consultation-meeting-template.md` | Consultation, Insights, Stories, Patterns, Meetings | Don't re-ask, go deeper |
| `hiring-direct` | `hiring-direct-template.md` | Consultation (candidate eval), Meetings, Insights | Prior assessments, probing |
| `hiring-agency` | `hiring-agency-template.md` | Consultation (agency eval), Meetings, Insights, Objections | Scorecard, red flags |
| `internal` | `internal-meeting-template.md` | Insights, Patterns, Tasks | Process issues, active work |
| `strategy` | `strategy-meeting-template.md` | Insights, Patterns, Stories, Objections, Lessons | Strategic intelligence |
| `1on1` | `one-on-one-template.md` | Tasks, Insights, Meetings | Workload, continuity |
