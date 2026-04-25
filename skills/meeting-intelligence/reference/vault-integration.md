# Vault Integration Reference

Per-type vault query strategies for meeting-intelligence prep. This is the core capability that transforms generic prep into relationship-aware intelligence briefings.

---

## Vault Database Quick Reference

| Database | Data Source ID | Key Fields |
|----------|---------------|------------|
| Topics (Clients) | `collection://{topics_data_source_id}` | Name, Status (ACTIVE/PROSPECT/LOST/COMPLETED) |
| Meetings | DB ID: `{meetings_database_id}` | Title, Date, Client, Type |
| Tasks | `collection://{tasks_data_source_id}` | Name, Owner, Due Date, Priority, Status, Client |
| Insights | `collection://{insights_data_source_id}` | Insight, Category, Client, Tags, Confidence |
| Objections | `collection://{objections_data_source_id}` | Objection, Status, Severity, Client, Resolution |
| Client Stories | `collection://{client_stories_data_source_id}` | Title, Client, Story Type, Usable In |
| Lessons Learned | `collection://{lessons_data_source_id}` | Lesson, Tags, Transferable To |
| Patterns | `collection://{patterns_data_source_id}` | Title, Pattern Type, Occurrences, Status |
| Consultation Notes | DB ID: `{consultation_notes_database_id}`, Data Source: `collection://{consultation_notes_data_source_id}` | Content, Sub-Category, TME Class, Client |
| Areas | `collection://{areas_data_source_id}` | Name, related Topics/Tasks |

---

## Per-Type Query Strategy

### Client Meeting

**Goal:** Full relationship context — know everything about this client before walking in.

**Queries (execute in parallel where possible):**

1. **Topics DB** — Client page for Status, relationship metadata
   ```
   notion-search: { query: "<client_name>", data_source_url: "collection://{topics_data_source_id}" }
   ```

2. **Consultation Notes** — Discovery profile (challenges, dream outcome, current efforts, tech stack)
   ```
   notion-search: { query: "<client_name>", data_source_url: "collection://{consultation_notes_data_source_id}" }
   ```

3. **Objections DB** — Unresolved concerns, historical objections with resolutions
   ```
   notion-search: { query: "<client_name>", data_source_url: "collection://{objections_data_source_id}" }
   ```

4. **Insights DB** — Client-specific insights (filter category: client, product, technical)
   ```
   notion-search: { query: "<client_name>", data_source_url: "collection://{insights_data_source_id}" }
   ```

5. **Client Stories** — Success stories, transformation narratives involving this client
   ```
   notion-search: { query: "<client_name>", data_source_url: "collection://{client_stories_data_source_id}" }
   ```

6. **Tasks DB** — Open tasks for this client (Status: Not started, In progress)
   ```
   notion-search: { query: "<client_name>", data_source_url: "collection://{tasks_data_source_id}" }
   ```

7. **Meetings DB** — Recent meetings with this client (for continuity)
   ```
   notion-search: { query: "<client_name>" } — filter results to Meetings DB
   ```

8. **Lessons Learned** — Lessons tagged with this client or their industry
   ```
   notion-search: { query: "<client_name>", data_source_url: "collection://{lessons_data_source_id}" }
   ```

**Pre-Read intelligence sections:**
- Relationship Timeline (from Meetings DB)
- Discovery Profile (from Consultation Notes — challenges, dream outcome, current efforts, tech stack)
- Open Objections with Recommended Responses (from Objections DB)
- Active Tasks & Commitments (from Tasks DB)
- Key Insights (from Insights DB)
- Relevant Stories (from Client Stories)
- Lessons Learned (from Lessons DB)

---

### Prospect Meeting

**Goal:** Maximize discovery preparation — know what you've already learned, identify gaps to probe.

**Queries:**

1. **Topics DB** — Prospect page for Status (should be PROSPECT)
2. **Consultation Notes** — Prior discovery data (often partial — identify gaps)
3. **Objections DB** — Concerns raised in previous interactions
4. **Insights DB** — Market and industry insights relevant to prospect's vertical
5. **Client Stories** — Success stories in similar industries (social proof ammunition)
6. **Meetings DB** — Previous meetings with this prospect

**Pre-Read intelligence sections:**
- Prospect Status & History (from Topics DB + Meetings DB)
- Discovery Profile (what we know so far — highlight gaps with "NOT YET DISCOVERED" markers)
- Objections History with Prepared Responses (from Objections DB)
- Social Proof Arsenal — relevant client stories by industry/challenge (from Client Stories)
- Market Intelligence relevant to prospect's space (from Insights DB)
- Discovery Questions — generated from gaps in consultation data

**Agenda shaping (vault-invisible):**
- Time allocation weighted toward undiscovered T.M.E. categories
- Question ordering informed by what we already know (don't re-ask)
- Social proof stories pre-selected for natural conversation insertion

---

### Consultation Meeting

**Goal:** Don't re-ask what's already known. Go deeper on gaps. Bring relevant transformation stories.

**Queries:**

1. **Consultation Notes** — Everything already captured for this client/prospect
2. **Insights DB** — Industry trends relevant to their vertical
3. **Client Stories** — Transformation stories matching their challenges
4. **Patterns DB** — Active patterns relevant to their situation
5. **Meetings DB** — Previous consultation sessions

**Pre-Read intelligence sections:**
- Known Discovery Profile (what we've already captured — DO NOT re-ask these)
- Discovery Gaps (which T.M.E. sub-categories are missing or thin)
- Industry Context (from Insights DB — trends, benchmarks)
- Transformation Stories to Share (from Client Stories — matched to their challenges)
- Active Patterns Relevant to Their Situation (from Patterns DB)

**Agenda shaping (vault-invisible):**
- Skip questions about already-known items
- Deep-dive questions for thin sub-categories
- Natural story-sharing moments planned for rapport building

---

### Hiring — Direct Candidate

**Goal:** Evaluate against known requirements, probe gaps from prior rounds, understand team fit.

**Queries:**

1. **Consultation Notes** — Prior round assessments (candidate evaluation data)
   ```
   notion-search: { query: "<candidate_name>", data_source_url: "collection://{consultation_notes_data_source_id}" }
   ```
2. **Meetings DB** — Previous interview sessions with this candidate
3. **Insights DB** — Team/technical insights (what skills are needed, gaps to fill)
   ```
   notion-search: { query: "<role_or_team>", data_source_url: "collection://{insights_data_source_id}" }
   ```
4. **Tasks DB** — Hiring-related tasks (reference checks, technical assessments)

**Pre-Read intelligence sections:**
- Candidate Assessment History (from Consultation Notes — adapted sub-categories)
- Prior Round Scores & Concerns (gaps/concerns to probe deeper)
- Team Needs & Technical Requirements (from Insights DB)
- Open Hiring Tasks (from Tasks DB)
- Recommended Probing Questions (generated from weak-signal areas)

---

### Hiring — Agency Evaluation

**Goal:** Evaluate agency against scorecard dimensions, compare to previous agency interviews.

**Queries:**

1. **Consultation Notes** — Prior agency evaluation data
   ```
   notion-search: { query: "<agency_name>", data_source_url: "collection://{consultation_notes_data_source_id}" }
   ```
2. **Meetings DB** — Previous meetings with this agency
3. **Insights DB** — Technical requirements, infrastructure needs
4. **Objections DB** — Prior concerns about this agency or agencies in general
5. **Patterns DB** — Agency evaluation patterns

**Pre-Read intelligence sections:**
- Agency Scorecard (10-dimension evaluation — populate with known data, highlight unknowns)
- Prior Evaluation Data (from Consultation Notes)
- Historical Objections & Red Flags (from Objections DB)
- Technical Requirements Checklist (from Insights DB)
- Comparison to Other Agencies (if multiple evaluated)
- Questions to Close Scorecard Gaps

---

### Internal Meeting

**Goal:** Process intelligence, recurring issues, active work context.

**Queries:**

1. **Insights DB** — Process and team insights (category: process, team)
2. **Patterns DB** — Active patterns (recurring issues, emerging themes)
3. **Tasks DB** — Active tasks for attendees or related projects
4. **Lessons Learned** — Recent lessons relevant to meeting topics

**Pre-Read intelligence sections:**
- Active Work Context (from Tasks DB — grouped by project/area)
- Process Insights (from Insights DB)
- Active Patterns & Recurring Issues (from Patterns DB)
- Relevant Lessons (from Lessons DB)

---

### Strategy Meeting

**Goal:** Maximum strategic intelligence — cross-meeting trends, systemic blockers, market positioning.

**Queries:**

1. **Insights DB** — Strategic, market, and financial insights
2. **Patterns DB** — All active patterns (broadest view)
3. **Client Stories** — Success stories (for strategic narrative)
4. **Objections DB** — Blocking objections (systemic blockers)
5. **Lessons Learned** — Strategic lessons, transferable insights
6. **Consultation Notes** — Market positioning data across clients

**Pre-Read intelligence sections:**
- Strategic Intelligence Summary (from Insights DB — strategic, market, financial categories)
- Cross-Meeting Patterns (from Patterns DB — ranked by significance)
- Systemic Blockers (from Objections DB — blocking + recurring)
- Success Narratives (from Client Stories — success + transformation types)
- Strategic Lessons (from Lessons DB — double-loop lessons prioritized)
- Market Positioning Data (synthesized from Consultation Notes across clients)

---

### 1:1 Meeting

**Goal:** Person-specific context — their workload, team dynamics, continuity from last 1:1.

**Queries:**

1. **Tasks DB** — Open tasks owned by or assigned to this person
2. **Insights DB** — Team insights (category: team)
3. **Meetings DB** — Recent 1:1 meetings with this person
4. **Patterns DB** — Team-related active patterns

**Pre-Read intelligence sections:**
- Workload Snapshot (from Tasks DB — open tasks, upcoming deadlines)
- Previous 1:1 Continuity (from Meetings DB — action items, topics discussed)
- Team Context (from Insights DB — team dynamics, morale signals)
- Relevant Patterns (from Patterns DB — team-related)

---

## Empty Vault Graceful Degradation

When vault queries return no results for a given section:

**Per-section fallback message:**
```
> No vault data found for [section]. Process past meetings with meeting-processor → meeting-vault to build your intelligence base.
```

**If ALL vault queries return empty:**
```
## Vault Intelligence

No historical data found for [client/topic]. This is the first time prepping for this context.

**To build your vault:**
1. Process past meeting transcripts with `meeting-processor`
2. Store extractions with `meeting-vault` (Store mode)
3. Future prep sessions will include relationship history, objection tracking, and discovery profiles.

Proceeding with workspace search and research enrichment only.
```

**Never skip the vault query step** — always attempt queries even if you suspect the vault is empty. Vault data may exist from other meeting chains.

---

## Rate Limit Handling

- **350ms between read queries** — stagger vault DB searches
- **Max 8 parallel searches** — Notion MCP rate limits at ~8 concurrent calls
- **Backoff on 429:** 2s → 4s → 8s (exponential)
- **Timeout after 3 retries** — skip that database, note in output

**Recommended execution pattern:**
1. First batch (parallel, up to 8): Topics DB + Consultation Notes + Objections + Insights + Tasks + Meetings + Client Stories + Lessons
2. Second batch (if needed): Patterns DB + any retries from first batch
3. Synthesize all results before generating documents

---

## Vault Intelligence → Document Mapping

### Pre-Read (Internal) — Full Transparency

Every piece of vault data appears in the pre-read with clear sourcing:

```markdown
## Vault Intelligence

### Relationship History
[From Meetings DB — chronological summary of interactions]

### Discovery Profile
[From Consultation Notes — T.M.E. challenges, dream outcome, current efforts, tech stack]

### Open Objections
| Objection | Severity | Status | Recommended Response |
|-----------|----------|--------|---------------------|
[From Objections DB — unresolved items with AI-generated response suggestions]

### Key Insights
[From Insights DB — categorized, with confidence indicators]

### Active Commitments
[From Tasks DB — open tasks, upcoming deadlines]

### Relevant Stories
[From Client Stories — titles with brief summaries, marked as usable-in context]

### Patterns & Trends
[From Patterns DB — active patterns relevant to this context]
```

### Agenda (External) — Vault-Invisible Shaping

Vault data silently informs:

| Vault Source | How It Shapes the Agenda |
|-------------|-------------------------|
| Open objections | Discussion topics include proactive resolution framing |
| Discovery gaps | Time allocated for questions that fill knowledge holes |
| Client stories | Talking points reference relevant success narratives (without citing the vault) |
| Active tasks | Agenda includes status check on commitments |
| Patterns | Topic ordering reflects identified trends |
| Relationship history | Tone and formality level calibrated to relationship stage |

**The audience should never know the agenda was vault-informed.** It should simply feel like a well-prepared, thoughtful agenda.

---

## Document Placement

Both output documents are created as **child pages of the Topic page** for the
client, prospect, or candidate. This matches meeting-reporter's pattern.

| Meeting Type | Parent | How to Find |
|-------------|--------|------------|
| client/prospect/consultation | Topic page (client/prospect) | `notion-search` in Topics DB |
| hiring-direct/hiring-agency | Topic page (candidate/agency) | `notion-search` in Topics DB (Hiring area) |
| internal/strategy | Project page or workspace root | `notion-search` in workspace |
| 1on1 | Workspace root | No Topic page |

### Doc Type Property

Set `Doc Type: Prep` on both documents. meeting-reporter sets `Doc Type: Summary`.
Under a single Topic page, the timeline looks like:

```
Client Topic Page
├── HALO FOODS QBR — Pre-Read (Internal)     [Doc Type: Prep]
├── HALO FOODS QBR — Agenda                   [Doc Type: Prep]
├── HALO FOODS QBR — Meeting Summary          [Doc Type: Summary]  ← from meeting-reporter
├── HALO FOODS Check-in — Pre-Read (Internal) [Doc Type: Prep]
├── HALO FOODS Check-in — Agenda              [Doc Type: Prep]
└── HALO FOODS Check-in — Meeting Summary     [Doc Type: Summary]
```

Users can create a Notion view filtered by Doc Type to see only prep or only summaries.

### Fallback

If Topic page not found: create at workspace root and flag in output.
