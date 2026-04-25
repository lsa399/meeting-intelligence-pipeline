---
name: meeting-vault
description: >
  STORE, QUERY, and ANALYZE meeting intelligence in Notion vault databases — the
  analytics and memory layer of the Meeting Intelligence Pipeline. Consumes the
  handoff JSON from meeting-processor. Seven databases: Insights, Objections, Client
  Stories, Lessons Learned, Patterns, Consultation Notes, Contacts.

  Three modes: Store (persist extraction to Notion + upsert contacts), Query (6 standard
  query types including client briefs and contact history), Analyze (cross-meeting
  pattern detection across 4 algorithms).

  Use when: (1) store a handoff JSON to the vault, (2) query the vault (brief me on X,
  find stories, show open objections), (3) analyze patterns across meetings, (4) look up
  a contact's meeting history, (5) find recurring themes in recent meetings, (6) weekly
  vault digest.

  Do NOT use when: (a) user wants to EXTRACT from a new transcript — use meeting-processor
  first; (b) user wants to ROUTE action items to Notion Tasks or draft emails — use
  meeting-reporter; (c) user wants to PREPARE for an upcoming meeting — use
  meeting-intelligence; (d) user wants to run the full pipeline — use /meeting-pipeline.

  Trigger verbs (owned by this skill): store, save-to-vault, query, search-vault,
  analyze, brief-me, find-patterns, cross-meeting, recurring, contact-history.
  Avoid triggering on bare "meeting" or "extract" — those belong to other pipeline skills.
---

# Meeting Vault

Store meeting intelligence in Notion, query it on demand, and detect cross-meeting patterns. This is the analytics and memory layer of the Meeting Intelligence system.

## Prerequisites

- **Notion MCP** installed and authenticated:
  `claude mcp add --transport http --scope user notion https://mcp.notion.com/mcp`
- **Vault databases exist** in Notion workspace:
  - Insights, Objections, Client Stories, Lessons Learned, Patterns, Consultation Notes
  - See `references/notion-vault-schema.md` for exact property schemas
  - If databases don't exist, this skill will guide you to create them
- **For Store mode**: meeting-processor output (extraction with route tags and confidence scores)
- **For Analyze mode**: minimum 3 processed meetings in the vault

## Reference Files

Read these per mode — do not load all upfront:

| File | Read When | Content |
|------|-----------|---------|
| `references/notion-vault-schema.md` | Store mode (Step 3), first-run DB discovery | 7 database schemas (including Contacts), creation templates, upsert algorithms, relation resolution, rich text constraints |
| `references/query-patterns.md` | Query mode (Step 3) | Notion MCP tool reference, rate limit handling, 6 standard query types, result formatting |
| `references/pattern-detection.md` | Store mode (Step 5), Analyze mode (Step 3) | 4 algorithms, Pattern DB management, minimum data checks, analysis output format |
| `../meeting-processor/references/handoff-contract.md` | Store mode (Step 1) | Handoff JSON schema v0.1.0 — required for validation on consume |

---

## Mode Detection

Determine the mode from the user's request:

| Mode | Signal Phrases | Action |
|------|---------------|--------|
| **Store** | "store these", "save to vault", "vault this", "store meeting data", "route to vault", "send to Notion vault", user provides meeting-processor output | Store extracted items in vault databases |
| **Query** | "brief me on", "find stories about", "what are the objections", "show me insights", "weekly digest", "search the vault", "what do we know about" | Search and retrieve from vault databases |
| **Analyze** | "find patterns", "cross-meeting analysis", "what keeps coming up", "meeting trends", "analyze our meetings", "recurring themes", "what's emerging" | Run pattern detection algorithms across vault data |

If ambiguous, ask: **"Would you like me to store data, query the vault, or run a cross-meeting analysis?"**

---

## Store Workflow

### Step 1: Load Handoff JSON

The vault's Store mode consumes the handoff JSON written by meeting-processor.

**Discovery priority:**

1. **Explicit path** provided as argument (`/meeting-vault store @path/to/file.json`)
2. **Conversation context** — if meeting-processor just ran in this session, its handoff path is the most recent
3. **Latest pointer** — `.claude/handoff/meetings/_latest.json`
4. **Interactive fallback** — if no handoff found, prompt:
   > "No handoff JSON found at `.claude/handoff/meetings/_latest.json`. Provide a path, or run `/meeting-processor` first to generate one."

**Version check** (required — fail loud on mismatch):

```
Read the handoff file
Parse contract_version
If contract_version is not "0.1.x": reject with clear error
  "This vault expects handoff contract 0.1.x — got {version}.
   Run /meeting-upgrade or re-process the transcript."
```

Read `../meeting-processor/references/handoff-contract.md` for full schema.

**Expected fields** (validated):
- `meeting.title`, `meeting.date`, `meeting.type`, `meeting.slug`
- `participants[]` — used for Contacts upsert in Step 3a
- 8 extraction categories, each item with `idempotency_key`
- `pipeline_state.extracted === true`

**Also accept (manual path):** Free-form items the user wants to store without a handoff. Map them to the closest category, assign confidence based on specificity, and generate idempotency keys in the same format.

### Step 2: Confirm Before Store (Tiered by Confidence)

Group items by confidence tier and present for review:

| Confidence | Tier | UX |
|------------|------|-----|
| 80-100 | High | "These [N] items look solid. Batch approve?" — list titles only |
| 50-79 | Medium | "These [N] items need review." — show title + key detail for each |
| 20-49 | Low | "These [N] items are uncertain." — show full detail, ask keep/discard per item |
| <20 | Discard | "Discarding [N] low-confidence items." — list titles for transparency |

**Fast path:** If user says "store all" or "skip confirmation", bypass tiered review and store everything with confidence >= 20.

**Present summary before storing:**
```
Ready to store:
- [N] insights (H: [n], M: [n], L: [n])
- [N] objections (H: [n], M: [n], L: [n])
- [N] client stories (H: [n], M: [n], L: [n])
- [N] lessons learned (H: [n], M: [n], L: [n])
Discarding: [N] items below confidence threshold

Confirm? (say "store all" to proceed, or review individual tiers)
```

### Step 3a: Upsert Contacts (run BEFORE category stores)

Contacts persist across meetings — every participant is either created once or updated with a new meeting appearance. Run this step first so contact page IDs are known before other categories reference them.

Read `references/notion-vault-schema.md` → "7. Contacts Database" for the upsert algorithm, matching logic, and create/update templates.

**Procedure:**

1. Discover Contacts DB if not cached. If missing, prompt user to create it (or skip contacts and continue).
2. For each participant in the handoff JSON:
   - Match by email (primary) → by name (fallback)
   - **New contact**: create with `Meeting Count: 1`, First Seen = Last Seen = meeting date
   - **Existing contact**: update Last Seen, increment Meeting Count, append meeting title to Meetings field. Do NOT overwrite manually-populated fields (Role, Company, Notes).
3. Cache each participant → contact page ID mapping for Step 3b.

**Rate limit:** 500ms between upserts. Batch reads before writes when possible.

### Step 3b: Check for Idempotency (before creating category pages)

For each extracted item, query the destination DB for existing pages with matching `Idempotency Key` property:

```
notion-query-database-view filter: Idempotency Key equals <item.idempotency_key>
```

- **Match found** → skip creation, record as "already-routed" in results
- **No match** → proceed to create

This makes Store mode **safe to re-run** after partial failures — no duplicate Notion pages.

### Step 3c: Create Pages in Vault Databases

Read `references/notion-vault-schema.md` for exact creation templates and property types.

**Execution order:**
1. Discover database IDs (if not cached) via `notion-search`
2. Resolve Meeting and Client page_ids for relations (use text fields — no relation resolution failures)
3. Create pages in each vault database, including `Idempotency Key` property:
   - Insights DB entries
   - Objections DB entries
   - Client Stories DB entries
   - Lessons Learned DB entries
   - Consultation Notes DB entries (if consultation items present)
4. Wait 500ms between each `notion-create-pages` call (rate limit)

**Rich text handling:**
- Truncate any field exceeding 2000 characters (see schema reference for truncation strategy)

### Step 4: Write Vaulted State + Report Results

**Write `.vaulted.json` sidecar** next to the handoff file at `.claude/handoff/meetings/{YYYY-MM-DD}_{slug}.vaulted.json`. Use atomic write (tmp-then-rename). This records Notion page IDs, contact upsert results, and pattern updates — downstream skills (reporter, pipeline orchestrator) consume it.

Schema per `../meeting-processor/references/handoff-contract.md` → "Schema — Vaulted State (v0.1.0)".

**Also update the primary handoff JSON** `pipeline_state.vaulted = true` (atomic re-write).

**Report to user:**

```
## Vault Store Complete

| Database | Stored | Idempotent Skip | New | Linked |
|----------|--------|-----------------|-----|--------|
| Insights | [n] | [n] | [n] | [n] with Meeting, [n] with Client |
| Objections | [n] | [n] | [n] | [n] with Meeting, [n] with Client |
| Client Stories | [n] | [n] | [n] | [n] with Meeting, [n] with Client |
| Lessons Learned | [n] | [n] | [n] | [n] with Meeting |
| Consultation Notes | [n] | [n] | [n] | [n] with Meeting, [n] with Client |
| Contacts | [n upserted] | — | [n new] | [n updated] |

Vaulted state → `.claude/handoff/meetings/{slug}.vaulted.json`

[Any warnings: unlinked items, truncated fields, rate limit retries, idempotency skips]
```

### Step 5: Post-Store Pattern Check (Lightweight)

Read `references/pattern-detection.md` — "Lightweight" section only.

After storing, run a quick check (1-3 API calls max):
1. Get tags from newly stored items
2. Query Patterns DB for existing patterns matching those tags
3. If match found: update pattern (increment count, add meeting relation)
4. If new threshold met (3+ meetings for a tag): create new pattern entry
5. Report any pattern updates or new patterns detected

```
### Pattern Check
- Updated: "[pattern title]" — now [N] occurrences across [N] meetings
- New pattern detected: "[tag]" — appeared in 3+ meetings
- No new patterns detected (checked [N] tags)
```

---

## Query Workflow

### Step 1: Parse Query Intent

Map user's request to one of 6 standard query types:

| Query Type | Intent Signals |
|------------|---------------|
| **Client Brief** | "brief me on [client]", "prep me for", "what do we know about [client]" |
| **Unresolved Objections** | "open objections", "unresolved concerns", "what's blocking" |
| **Stories About [Topic]** | "find stories about", "case studies for", "examples of" |
| **Active Patterns** | "what patterns", "what's emerging", "recurring themes" |
| **Weekly Digest** | "this week", "weekly review", "what happened this week" |
| **Insights About [Topic]** | "insights about", "what do we know about [topic]", "intelligence on" |
| **Consultation Profile** | "what are [client]'s challenges", "what tech does [client] use", "discovery data for [client]", "consultation notes for" |
| **Candidate Evaluation** | "what do we know about [candidate]", "candidate evaluation for", "hiring notes for", "interview notes for [candidate]", "agency evaluation for" |
| **Contact History** | "who from [client] have we met with", "contact history for [person]", "how many times have we spoken to [person]", "last time we met [person]", "who at [company]" |

If the query doesn't map cleanly, ask the user to clarify which vault databases to search.

### Contact History Query Details

Query the Contacts DB for a person or company:

- **By person:** search by Name, return Meeting Count, First Seen, Last Seen, Meetings list, Role, Company, Notes
- **By company:** query Contacts where Company contains X, or filter by Client field, return all contacts sorted by Last Seen descending

**Output format:**

```markdown
## Contact History — [Person Name]

| Field | Value |
|-------|-------|
| Role | [Role] |
| Company | [Company] |
| Email | [Email] |
| First Seen | [Date] |
| Last Seen | [Date] (X days ago) |
| Meeting Count | [N] |

### Meetings Attended
- [Meeting Title] — [Date]
- ...

### Suggested Follow-ups
- "Brief me on [company]"
- "Show objections from meetings with [person]"
- "Find client stories mentioning [person]"
```

### Step 2: Discover Database IDs

If not already cached in conversation context:
1. Run `notion-search` for each required database
2. Cache IDs for subsequent queries in this session

### Step 3: Execute Query

Read `references/query-patterns.md` for the matching query type's execution steps.

Follow the documented execution pattern for the identified query type:
- Use correct Notion MCP tools (`notion-search` vs `notion-query-database-view`)
- Respect rate limits (350ms between reads, backoff on 429)
- Handle pagination for large result sets (100 results per page)

### Step 4: Format and Present Results

Follow the result format from `references/query-patterns.md` for the query type:
- Include metadata header (query, databases searched, result count)
- Show top 10 results with pagination offer
- For zero results: provide guidance (alternative queries, check if DB has data)

### Step 5: Offer Follow-Ups

After presenting results, suggest related queries:

```
### Related Queries
- "[suggested follow-up 1]"
- "[suggested follow-up 2]"
- "[suggested follow-up 3]"
```

**Follow-up suggestions by query type:**

| Original Query | Follow-Up Suggestions |
|---------------|----------------------|
| Client Brief | "Show unresolved objections for [client]", "Find stories about [client's industry]" |
| Unresolved Objections | "Brief me on [most-mentioned client]", "Find patterns in objections" |
| Stories About [Topic] | "Insights about [same topic]", "Which clients mentioned [topic]?" |
| Active Patterns | "Analyze [specific pattern] in depth", "Brief me on [related client]" |
| Weekly Digest | "Compare to last week", "Show unresolved items" |
| Insights About [Topic] | "Stories about [same topic]", "Objections related to [topic]" |
| Consultation Profile | "Show [client]'s dream outcome", "What are [client]'s current efforts?", "Full discovery profile for [client]" |
| Candidate Evaluation | "Show [candidate]'s tech stack", "What concerns came up for [candidate]?", "Compare candidates for [role]" |

---

## Analyze Workflow

### Step 1: Determine Analysis Scope

| User Says | Scope |
|-----------|-------|
| "Analyze all meetings" | All vault data |
| "Analyze meetings with [client]" | Filter to specific client |
| "Analyze last month" / date range | Filter by date |
| "What patterns across our meetings?" | All vault data |
| "Analyze objections" | Specific algorithm (#2) |

### Step 2: Fetch and Validate Data

1. Query Meetings DB for count of processed meetings in scope
2. **Minimum data check: 3+ meetings required**
   - If fewer: "You have [N] processed meetings [in scope]. Pattern analysis works best with 3+ meetings. Process more meetings first, then come back for analysis."
   - If exactly 3: proceed but note limited data in output
3. Query vault databases for all entries in scope (paginate as needed)
4. Respect rate limits: 350ms between queries, 1000ms pause after 5+ calls

### Step 3: Run Pattern Detection Algorithms

Read `references/pattern-detection.md` for full algorithm details.

Run algorithms based on scope:

| Scope | Algorithms |
|-------|-----------|
| All meetings | All 4: Recurring Topics, Recurring Objections, Client Trends, Insight Clusters |
| Specific client | #3 (Client Trends) primary, #1 and #2 filtered to client |
| Specific category | Matching algorithm only (e.g., "analyze objections" → #2) |
| Date range | All 4, filtered to range |

### Step 4: Present Findings

Use the "Full Analysis Output Format" from `references/pattern-detection.md`:

1. Summary (2-3 sentences)
2. Patterns ranked by significance
3. Meta-observations (cross-algorithm synthesis)
4. Recommended actions (prioritized)
5. Data quality notes

### Step 5: Manage Patterns and Next Steps

After presenting analysis:
1. Create/update Pattern entries for newly detected patterns
2. Report pattern DB changes
3. Suggest next steps:

```
### Next Steps
- "Store these patterns" — save newly detected patterns to the Patterns DB
- "Brief me on [client with notable trend]" — dig into a specific client
- "Show me the [specific pattern] details" — examine a pattern more closely
- "Run analysis again after processing more meetings" — improve data quality
```

---

## First-Run Setup

If this is the first time running meeting-vault:

1. **Discover databases**: Run `notion-search` for each of the 6 vault database names
2. **Report findings**:
   - Found: list database names and IDs
   - Missing: list which databases need to be created
3. **Guide creation**: For missing databases, provide:
   - Exact property names and types from `references/notion-vault-schema.md`
   - Instructions: "Create a new database in Notion with these properties, then run meeting-vault again"
4. **Verify text fields**: Confirm Meeting and Client properties exist as text fields in all vault databases

---

## Example Invocations

**Store mode:**
- "Store these meeting extractions in the vault" → Store workflow with confirmation
- "Vault all of this, skip confirmation" → Store workflow, fast path
- "Save just the insights and stories" → Store workflow, filtered categories

**Query mode:**
- "What are Halo Foods's primary challenges?" → Consultation Profile query
- "Brief me on Halo Foods" → Client Brief query
- "What objections are still unresolved?" → Unresolved Objections query
- "Find client stories about onboarding" → Stories About [Topic] query
- "What happened in meetings this week?" → Weekly Digest query

**Analyze mode:**
- "What patterns are emerging across our meetings?" → Full analysis, all algorithms
- "Analyze our relationship with Client X" → Client-scoped analysis
- "What objections keep coming up?" → Algorithm #2 focused
