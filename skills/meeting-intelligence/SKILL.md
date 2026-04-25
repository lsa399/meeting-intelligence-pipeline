---
name: meeting-intelligence
description: >
  Pipeline-aware pre-meeting preparation system. Detects meeting type (8 types: client,
  prospect, consultation, hiring-direct, hiring-agency, internal, strategy, 1on1),
  pulls historical intelligence from vault databases, classifies participants,
  and generates type-adaptive prep documents.
  Creates two documents: internal pre-read (full vault transparency) and external
  agenda (vault-invisible but vault-informed).
  Use when: (1) preparing for any meeting, (2) "prep me for the call with [client]",
  (3) "get me ready for [meeting]", (4) creating meeting agendas, (5) pre-meeting
  research and briefing, (6) interview prep for candidates or agencies.
  Trigger keywords: meeting prep, prep me, get ready for, meeting agenda, pre-read,
  brief me before, prepare for call, interview prep, meeting intelligence, pre-meeting.
  Part of the Meeting Intelligence Pipeline: meeting-intelligence (prep) →
  meeting-processor (extract) → meeting-vault (store) → meeting-reporter (distribute).
tools:
  - Notion
  - Firecrawl
---

# Meeting Intelligence

Pipeline-aware pre-meeting preparation. Detects meeting type, pulls vault intelligence, classifies participants, and generates type-adaptive prep documents with both an internal pre-read and an external agenda.

## Prerequisites

- **Notion MCP** installed and authenticated:
  `claude mcp add --transport http --scope user notion https://mcp.notion.com/mcp`
- **Vault databases** (optional but dramatically improve prep quality):
  Insights, Objections, Client Stories, Lessons Learned, Patterns, Consultation Notes
  in the Meeting Intelligence Vault. If absent, skill degrades gracefully to workspace search + research.

## Reference Files

Read these on demand — do not load all upfront:

| File | Read When | Content |
|------|-----------|---------|
| `reference/vault-integration.md` | Step 3 (vault queries) | Per-type vault query strategies, DB IDs, rate limits |
| `reference/template-selection-guide.md` | Step 2 (type detection) | 8-type detection algorithm, participant classification |
| `reference/client-meeting-template.md` | Type = client | Client check-in, QBR, project review |
| `reference/prospect-meeting-template.md` | Type = prospect | Discovery, demo, proposal walkthrough |
| `reference/consultation-meeting-template.md` | Type = consultation | Needs assessment, deep-dive discovery |
| `reference/hiring-direct-template.md` | Type = hiring-direct | Developer interview prep |
| `reference/hiring-agency-template.md` | Type = hiring-agency | Agency evaluation prep |
| `reference/internal-meeting-template.md` | Type = internal | Team, standup, sprint, retro, decision |
| `reference/strategy-meeting-template.md` | Type = strategy | Planning, market analysis, roadmap |
| `reference/one-on-one-template.md` | Type = 1on1 | Manager/report one-on-one |

---

## Workflow

### Step 1: Accept Input

Three input methods — adapt to what the user provides:

**Calendar details**: Title, date, attendees, purpose, duration
```
"Prep me for the Halo Foods QBR tomorrow at 2pm with Jane (CTO) and Bob (VP Product)"
```

**Notion meeting page**: User provides a link or page reference
```
"Prep me for this meeting: <notion-page-url>"
→ Fetch the page to extract title, attendees, date, context
```

**Verbal request**: Informal description
```
"Get me ready for the call with Halo Foods"
→ Extract what you can, ask for missing details
```

**Required information** (ask if missing):
- Who is this meeting with? (company/person name)
- What's the purpose? (check-in, discovery, interview, planning, etc.)
- When is it? (date/time)

**Nice-to-have** (proceed without):
- Specific attendee names and titles
- Duration
- Specific topics to cover

### Step 2: Detect Type & Classify Participants

Read `reference/template-selection-guide.md` for the full algorithm.

**Quick detection flow** (priority order):

1. **Topics DB lookup** — Search for attendee company/name:
   ```
   notion-search: { query: "<name>", data_source_url: "collection://{topics_data_source_id}" }
   ```
   - ACTIVE → `client`, PROSPECT → `prospect`

2. **Title keywords** — "interview" → `hiring-direct`, "agency" → `hiring-agency`,
   "discovery" → `consultation`, "strategy" → `strategy`, "1:1" + 2 people → `1on1`

3. **Attendee composition** — All team → `internal`, mix → ask user

4. **Ambiguous** → Present 8 options, ask user to choose

**Classify each participant**: Decision Maker / Influencer / Champion / Evaluator / New Contact / Team Member

### Step 3: Query Vault Intelligence

Read `reference/vault-integration.md` for per-type query strategies and database IDs.

Execute type-specific vault queries. Key principle: **query strategy varies by meeting type**.

| Type | Primary Vault DBs | Key Intelligence |
|------|-------------------|------------------|
| `client` | All 6 + Meetings + Tasks | Full relationship context |
| `prospect` | Consultation, Objections, Insights, Stories, Meetings | Discovery gaps, social proof |
| `consultation` | Consultation, Insights, Stories, Patterns, Meetings | Don't re-ask known info |
| `hiring-direct` | Consultation (candidate), Meetings, Insights | Prior assessments, probing |
| `hiring-agency` | Consultation (agency), Meetings, Insights, Objections | Scorecard, red flags |
| `internal` | Insights, Patterns, Tasks | Process issues, active work |
| `strategy` | Insights, Patterns, Stories, Objections, Lessons | Strategic intelligence |
| `1on1` | Tasks, Insights, Meetings | Workload, continuity |

**Empty vault graceful degradation**: If vault returns no data, include:
```
> No vault data found for [client]. Process past meetings with meeting-processor
> to build your vault. Proceeding with workspace search and research enrichment.
```

### Step 4: Search Notion Workspace

Beyond vault databases, search the broader Notion workspace:

```
notion-search: { query: "<meeting topic or client name>" }
```

Look for:
- Project pages (status, goals, timelines)
- Previous meeting notes (continuity)
- Specifications or design docs (technical context)
- Open tasks in relevant projects
- Reports or dashboards (metrics)

Fetch relevant pages with `notion-fetch` to extract details.

### Step 5: Enrich with Research

Go beyond Notion data using **Firecrawl web research** and Claude general knowledge.

**Web research with Firecrawl** (use for external meeting types — client, prospect, consultation, hiring):

1. **Company/person search** — recent news, company profile, industry context:
   ```
   firecrawl_search: { query: "<company_name> <industry> recent news" }
   ```

2. **Scrape specific URLs** — if the user provides a company website, LinkedIn, or portfolio:
   ```
   firecrawl_scrape: { url: "<provided_url>" }
   ```

3. **Competitive/market intel** — for prospect and strategy meetings:
   ```
   firecrawl_search: { query: "<industry> trends challenges 2026" }
   ```

**Per-type research focus:**

| Meeting Type | Firecrawl Search | Claude Knowledge |
|-------------|-----------------|-----------------|
| `client` | Recent company news, industry shifts | Project best practices, delivery patterns |
| `prospect` | Company website, team bios, funding/size | Procurement patterns, discovery frameworks |
| `consultation` | Industry benchmarks, competitor landscape | Transformation frameworks, T.M.E. patterns |
| `hiring-direct` | Candidate LinkedIn/portfolio, GitHub | Assessment criteria, technical evaluation topics |
| `hiring-agency` | Agency website, case studies, reviews | Market rates, contract best practices |
| `internal` | — (skip web research) | Process improvement, facilitation techniques |
| `strategy` | Market reports, competitor moves, trends | Strategic frameworks, positioning models |
| `1on1` | — (skip web research) | Coaching frameworks, feedback techniques |

**Rules:**
- Clearly label sources: `[Vault]`, `[Notion]`, `[Web]`, `[Claude]` in the pre-read
- Don't fabricate facts — if Firecrawl returns nothing useful, fall back to Claude knowledge
- Skip Firecrawl for internal and 1on1 types (no external research needed)
- Respect rate limits — max 3 Firecrawl searches per prep session

### Step 6: Generate Internal Pre-Read

Read the type-specific template from `reference/` for the detected meeting type.

Use `notion-create-pages` to create the internal pre-read:

**Title**: `[Topic/Client] — Pre-Read (Internal) — [Date]`

**Structure** (type-adaptive — see template for full structure):
1. **Meeting Details** — Date, attendees with classifications, purpose
2. **Vault Intelligence** — Type-specific sections from vault data
3. **Workspace Context** — From Notion search results
4. **Research Context** — Claude enrichment
5. **Discussion Strategy / Questions** — Type-specific preparation
6. **Desired Outcomes** — What we need from this meeting

**Audience**: Internal team only. Full transparency on vault data, strategy, and honest assessments.

**Size**: Keep to 2-3 pages maximum. Dense, actionable, no fluff.

### Step 7: Generate External Agenda

Use `notion-create-pages` to create the external agenda:

**Title**: `[Topic/Client] — Agenda — [Date]`

**Structure** (type-adaptive — see template for full structure):
1. **Meeting Details** — Date, duration, attendees
2. **Objective** — Clear, audience-appropriate goal (1-2 sentences)
3. **Agenda Items** — Time-boxed topics
4. **Discussion Topics** — Key items to cover
5. **Next Steps / Action Items** — To be filled during meeting
6. **Resources** — Links to relevant materials

**Audience**: All participants (internal + external).
**Tone**: Professional, focused, well-prepared.

**Critical rule**: Zero vault data visible. Vault intelligence silently shapes topic selection, time allocation, question framing, and discussion ordering. The audience should never know the agenda was vault-informed — it should simply feel like a thoughtfully prepared agenda.

### Step 8: Create in Notion & Link

1. **Find the Topic page** (for external meeting types):
   ```
   notion-search: { query: "<client_name>", data_source_url: "collection://{topics_data_source_id}" }
   ```
   Pick the page with exact title match.

2. **Create both documents as children** of the Topic page:
   - `notion-create-pages` with parent = topic_page_id
   - Set Doc Type property: "Prep" (distinguishes from meeting-reporter's "Summary" pages)

3. **Placement by meeting type:**
   | Type | Parent Page | Lookup |
   |------|------------|--------|
   | client, prospect, consultation | Client/Prospect Topic page | Topics DB search |
   | hiring-direct, hiring-agency | Candidate/Agency Topic page (Hiring area) | Topics DB search |
   | internal, strategy | Related project page, or workspace root | Notion workspace search |
   | 1on1 | Workspace root | No Topic page expected |

4. **Fallback**: If Topic page not found → create at workspace root, flag:
   "Created at workspace root — Topic page '[Name]' not found"

5. **Cross-link**: Pre-read ↔ agenda, both → source project/client pages

6. **Doc Type property**: Set to "Prep" on both documents. This pairs with
   meeting-reporter which sets "Summary". Under a client Topic page, users can
   filter by Doc Type to see only prep docs or only summaries.

Report to user:
```
Meeting prep complete for [Client/Topic] — [Date]

Created:
- Pre-Read (Internal): [link] — includes vault intelligence, discussion strategy
- Agenda: [link] — professional, time-boxed, vault-informed
- Parent: [Topic page name] | Doc Type: Prep

Meeting type: [type] | Participants: [N] classified
Vault data: [N] insights, [N] objections, [N] stories, [N] tasks found
```

---

## Two-Document Model

Every meeting prep produces two documents:

### Pre-Read (Internal)
- **Full vault transparency** — all historical data visible with sources
- **Honest assessments** — challenges, risks, concerns
- **Strategy** — discussion approach, objection responses, story ammunition
- **Recommendations** — what to push for, what to avoid

### Agenda (External)
- **Zero vault content** — audience never sees vault data
- **Vault-informed structure** — topics, ordering, time allocation shaped by intelligence
- **Professional tone** — polished, focused, client-appropriate
- **Actionable format** — time-boxed, clear objectives, space for notes

---

## Best Practices

1. **Always create both documents** for external meetings. Internal-only meetings can skip the separate pre-read if the agenda has enough context.
2. **Start with type detection** — the template and vault strategy depend on it.
3. **Vault first, workspace second, research third** — layer intelligence from most specific to most general.
4. **Mark discovery gaps** (prospect/consultation) — "NOT YET DISCOVERED" markers generate better questions.
5. **Keep pre-read to 2-3 pages** — dense and actionable beats comprehensive and overwhelming.
6. **Share early** — 24+ hours for important meetings. Same-day is acceptable for routine check-ins.
7. **Distinguish sources** — Label vault data, Notion workspace data, and Claude research separately.
8. **Graceful degradation** — Empty vault is fine. The skill adds value through workspace search and research even without vault data.

---

## Common Issues

| Issue | Fix |
|-------|----------|
| Can't determine meeting type | Ask user — present the 8 options |
| No vault data found | Proceed with workspace search + research. Note the gap. |
| Client not found in Topics DB | Search broader Notion, ask user for details |
| Too much vault data | Prioritize by confidence score and recency |
| Attendees unknown | Focus on company-level prep, classify after first contact |
| Research too generic | Focus on specific insights for this client/industry, not platitudes |

---

## Pipeline Integration

This skill is the **front door** of the Meeting Intelligence Pipeline:

```
meeting-intelligence (PREP — before meeting)
    ↓
meeting-processor (EXTRACT — after meeting, from transcript)
    ↓
meeting-vault (STORE — save extracted intelligence)
    ↓
meeting-reporter (DISTRIBUTE — route tasks, create reports, send emails)
    ↓
meeting-intelligence (PREP — next meeting, now with vault data!)
```

Each meeting processed builds the vault. Each future prep session gets richer. The flywheel effect: more meetings processed = better prep = better meetings = richer extractions.

---

## Examples

- [examples/customer-meeting.md](examples/customer-meeting.md) — Vault-powered client prep
- [examples/hiring-direct-meeting.md](examples/hiring-direct-meeting.md) — Developer interview prep
