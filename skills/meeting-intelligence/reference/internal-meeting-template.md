# Internal Meeting Template

Use for team meetings, operational syncs, standups, sprint reviews, retrospectives, and any meeting where all attendees are team members.

---

## Pre-Read (Internal)

```markdown
# [Meeting Topic] — Pre-Read — [Date]

## Meeting Details
**Date**: [Date/Time]
**Duration**: [Duration]
**Attendees**: [Team members]
**Type**: [Standup / Sprint review / Retro / Team sync / Operational / Decision]
**Related**: <mention-page url="...">[Project/Area]</mention-page>

## Vault Intelligence

### Active Work Context
[From Tasks DB — grouped by project or area]

**[Project/Area 1]:**
| Task | Owner | Due Date | Status |
|------|-------|----------|--------|
| [task] | [owner] | [date] | [status] |

**[Project/Area 2]:**
| Task | Owner | Due Date | Status |
|------|-------|----------|--------|

**Summary**: [N] total open tasks, [N] overdue, [N] due this week, [N] blocked

### Process Insights
[From Insights DB — process/team categories]
- **[Process]**: [Insight about how we work] — [Why it matters]
- **[Team]**: [Team dynamic observation] — [Action implication]

### Active Patterns & Recurring Issues
[From Patterns DB — active status]
| Pattern | Occurrences | Trend | Relevance to This Meeting |
|---------|------------|-------|--------------------------|
| [pattern] | [N meetings] | [growing/stable/declining] | [Why it matters here] |

### Relevant Lessons
[From Lessons DB — recent or topically relevant]
- [Lesson] — Source: [meeting date] — Applies here because: [connection]

> No vault data found for [section]. Process past team meetings with meeting-processor to build institutional knowledge.

## Workspace Context
[From Notion — project pages, recent updates]
- [Project status updates]
- [Recent decisions or changes]
- [Upcoming milestones or deadlines]

## Discussion Topics
[Prioritized based on vault intelligence + workspace context]
1. **[Topic]** — [Why it needs discussion, informed by patterns/insights]
2. **[Topic]** — [Blocking issue or decision needed]
3. **[Topic]** — [Strategic or process improvement]

## Decisions Needed
- [ ] [Decision 1] — [Context and options]
- [ ] [Decision 2] — [Context and options]
```

---

## Agenda (External — Shared with Team)

```markdown
# [Meeting Topic] — [Date]

## Meeting Details
**Date**: [Date/Time]
**Duration**: [Duration]
**Attendees**: [Names]

## Objective
[Clear purpose — what we need to accomplish in this meeting]

## Agenda

**1. Quick Updates** (5 min)
- [Round-robin or structured updates]

**2. [Main Topic 1]** ([time] min)
- [Discussion point — informed by patterns/insights]
- [Decision to make if applicable]

**3. [Main Topic 2]** ([time] min)
- [Discussion point]
- [Relevant context]

**4. [Blockers / Issues]** ([time] min)
- [Known blockers from task data]
- [Process issues to address]

**5. Action Items & Next Steps** (5 min)
- [Capture commitments]
- [Follow-up scheduling]

## Pre-Read
- <mention-page url="...">[Relevant project page]</mention-page>
- <mention-page url="...">[Related spec or doc]</mention-page>
```

---

## Sub-Type Adaptations

### Standup / Daily Sync
- Compress to 15 min
- Focus: Blockers, today's priorities, help needed
- Vault: Tasks DB only (overdue + due today)

### Sprint Review
- Focus: Demo completed work, team feedback
- Vault: Tasks DB (completed this sprint) + Patterns DB (velocity trends)

### Retrospective
- Focus: What worked, what didn't, what to try
- Vault: Patterns DB (recurring issues) + Lessons DB (recent lessons) + Insights DB (process insights)
- Template structure: Start/Stop/Continue or Liked/Learned/Lacked

### Decision Meeting
- Focus: Options analysis, trade-offs, clear decision
- Vault: Insights DB (relevant data) + Lessons DB (similar past decisions)
- Template structure: Context → Options → Pros/Cons → Recommendation → Discussion → Decision

---

## Vault-Informed Agenda Shaping

| Vault Source | How It Shapes the Agenda |
|-------------|-------------------------|
| Overdue tasks | "Blockers" section addresses deadline risks |
| Active patterns | Topics include recurring issues that need systemic fixes |
| Process insights | Discussion framed around observed inefficiencies |
| Recent lessons | Retro/review sections reference specific past learnings |
| Task distribution | Workload balance visible for capacity discussions |
