# Meeting Extraction Output Template

Use this template to present extracted meeting intelligence. Fill in each section from extraction pass outputs. Omit empty categories (e.g., no client stories for internal meetings).

---

## Meeting: [Title]

| Field | Value |
|-------|-------|
| Date | [YYYY-MM-DD] |
| Duration | [N] minutes |
| Type | [client / prospect / internal / standup / strategy / 1on1] |
| Participants | [Name (Role/Company), Name (Role/Company)] |
| Extraction Mode | [quick / deep / focused] |
| Passes Completed | [1-5] |

---

## Executive Summary

[3-5 sentences: purpose, key decisions, critical outcomes. Written for someone who wasn't there.]

---

## Action Items

| # | Action | Owner | Deadline | Priority | Confidence | Route |
|---|--------|-------|----------|----------|------------|-------|
| 1 | [Verb phrase] | [Name] | [Date/TBD] | [H/M/L] | [0-100] | [notion-tasks/review] |
| 2 | [Verb phrase] | [Name] | [Date/TBD] | [H/M/L] | [0-100] | [notion-tasks/review] |

> **Source:** "[verbatim quote]" — [Speaker]

---

## To-Dos

| # | To-Do | Suggested Owner | Category | Confidence |
|---|-------|----------------|----------|------------|
| 1 | [Task] | [Name/Anyone] | [admin/research/follow-up/misc] | [0-100] |

---

## Insights

### [Category]: [Insight Title]

**Insight:** [Clear, actionable statement]
**Why It Matters:** [1-2 sentences]
**Confidence:** [0-100]
**Tags:** [keyword1, keyword2]

> "[Source quote]" — [Speaker]

*[Repeat for each insight, grouped by category]*

---

## Objections

### [Objection Title]

| Field | Value |
|-------|-------|
| Raised By | [Name/Role] |
| Severity | [blocking / significant / minor] |
| Status | [resolved / unresolved / deferred] |
| Resolution | [How addressed, or "Unresolved"] |

**Context:** [What prompted this]

> "[Source quote]" — [Speaker]

*[Repeat for each objection]*

---

## Client Stories

### [Story Title]

| Field | Value |
|-------|-------|
| Client | [Name or Anonymous] |
| Type | [success / challenge / transformation / testimonial] |
| Usable In | [proposal / case-study / marketing / training] |
| Confidence | [0-100] |

**Situation:** [Starting state]
**Complication:** [What changed / challenge]
**Resolution:** [How resolved / outcome]
**Metrics:** [Numbers if available]

> "[Key quote]" — [Speaker]

*[Repeat for each story]*

---

## Lessons Learned

### [Lesson Title]

**Lesson:** [Clear statement]
**Why It Matters:** [Impact and significance]
**Transferable To:** [Other contexts]
**Tags:** [keywords]

> "[Source quote]" — [Speaker]

*[Repeat for each lesson]*

---

## Consultation Intelligence

*[Include only for consultation, prospect, or client meetings where discovery data was captured.]*

### Primary Challenges

| # | Challenge | T.M.E. | Confidence |
|---|-----------|--------|------------|
| 1 | [Challenge description] | [Time/Money/Energy] | [0-100] |

> "[Source quote]" — [Speaker]

### Dream Outcome

- [What the client's ideal success looks like]

> "[Source quote]" — [Speaker]

### Current Efforts

- [What they're already doing, and whether it's working]

> "[Source quote]" — [Speaker]

### Bigger Picture / Vision

- [Strategic context, mission, growth plans]

> "[Source quote]" — [Speaker]

### Tech Stack

| Tool/Platform | Used By | Used For |
|--------------|---------|----------|
| [Tool name] | [Leadership/Team/Clients] | [Purpose] |

> "[Source quote]" — [Speaker]

---

## Detailed Summary

### [Topic 1 from structural map]

[Summary of discussion, decisions, and outcomes for this topic]

### [Topic 2]

[Summary of discussion, decisions, and outcomes for this topic]

*[Continue for each topic]*

---

## Client-Facing Summary

*[Include only for client/prospect meetings. Professional tone, commitments and next steps only.]*

**Key Takeaways:**
1. [Takeaway]
2. [Takeaway]

**Our Commitments:**
- [What we will do, by when]

**Your Next Steps:**
- [What the client agreed to do]

**Timeline:**
- [Key dates and milestones]

---

## Extraction Metadata

```
processed_date: [YYYY-MM-DD]
extraction_mode: [quick/deep/focused]
passes_completed: [1-5]
items_extracted:
  action_items: [n]
  todos: [n]
  insights: [n]
  objections: [n]
  client_stories: [n]
  lessons_learned: [n]
confidence_distribution:
  high (80-100): [n] items
  medium (50-79): [n] items
  low (20-49): [n] items
  discarded (<20): [n] items
```

---

## Routing Summary

Ready to route these outputs:

| Destination | Items | Action |
|-------------|-------|--------|
| **meeting-reporter** → Notion Tasks | [n] action items, [n] to-dos | Create tasks routed by owner |
| **meeting-reporter** → Notion Summary | Executive + client-facing summary | Create page under client |
| **meeting-vault** → Insights DB | [n] insights | Store for cross-meeting analysis |
| **meeting-vault** → Objections DB | [n] objections | Track patterns |
| **meeting-vault** → Client Stories DB | [n] stories | Available for proposals |
| **meeting-vault** → Lessons DB | [n] lessons | Institutional knowledge |
| **meeting-vault** → Consultation Notes DB | [n] consultation items | Discovery intelligence |
| **meeting-reporter** → Client page | Discovery Profile | Write to client's Notion page |

**Confirm routing?** Say "route all" to send everything, or specify which categories to route.
