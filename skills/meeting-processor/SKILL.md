---
name: meeting-processor
description: >
  EXTRACT structured intelligence from meeting transcripts. The first stage of the
  Meeting Intelligence Pipeline — produces a handoff JSON that meeting-vault and
  meeting-reporter consume. Extracts 8 categories (action items, insights, objections,
  client stories, lessons, consultation intelligence, to-dos, summaries) using a 5-pass
  strategy with ORID framework and 0-100 confidence scoring.

  Use when: (1) extract from a meeting transcript, (2) analyze a transcript for insights,
  (3) pull action items out of a transcript, (4) process a Notion AI / Granola / Fellow
  transcript, (5) extract client stories from a call recording, (6) turn a transcript
  into structured data.

  Do NOT use when: (a) user wants to STORE or ROUTE already-extracted data — use
  meeting-vault or meeting-reporter instead; (b) user wants to PREPARE for an upcoming
  meeting — use meeting-intelligence; (c) user wants to DISTRIBUTE meeting results
  (tasks, emails, PDFs) — use meeting-reporter; (d) user wants to run the full
  end-to-end flow with checkpoints — use /meeting-pipeline.

  Trigger verbs (owned by this skill): extract, analyze, process, pull-out, parse,
  decompose. Avoid triggering on bare "meeting" — other pipeline skills use that noun.
---

# Meeting Processor

Extract 8 categories of structured intelligence from meeting transcripts using a research-backed multi-pass strategy. Outputs route to meeting-vault (analytics) and meeting-reporter (operational).

## Prerequisites

- **Transcription source** — At least one of:
  - Notion MCP installed (preferred — Notion AI meeting notes with summary + full transcript)
  - Granola MCP installed (device-level capture, no bot, works offline)
  - Fellow MCP installed
  - Or: user provides transcript text directly
- **For routing outputs**: meeting-vault and meeting-reporter skills (optional — processor works standalone)
- **For deliverables**: file-factory skill (optional — for PDF/PPTX generation)

## Reference Files

Read these during extraction — do not load all upfront:

| File | Read When | Content |
|------|-----------|---------|
| `references/multi-pass-strategy.md` | Deep mode extraction (Step 4) | 5-pass framework, ORID mapping, per-pass instructions, confidence scoring |
| `references/extraction-taxonomy.md` | Any extraction (Step 4) | 8-category schemas, signal phrase tables, quality criteria |
| `references/transcript-fetch-patterns.md` | Fetching transcript (Step 2) | Notion/Granola/Fellow MCP tool signatures, fallback chain |
| `references/handoff-contract.md` | Writing handoff (Step 6) | JSON schema v1.0 for pipeline handoff — required for vault/reporter to consume extraction |
| `templates/meeting-extraction-template.md` | Presenting results (Step 5) | Output format with routing annotations |

---

## Workflow

### Step 1: Identify the Meeting

Determine which meeting to process from user's request:

| User Says | Action |
|-----------|--------|
| Provides raw transcript text | Use directly → skip to Step 3 |
| Names a meeting or date | Search via MCP (Step 2) |
| "Latest meeting" / "today's meeting" | Query transcription tool for most recent |
| "Unprocessed meetings" | Query Notion Meetings DB where Processed = false |
| Provides a file path | Read the file |

Extract available metadata: date, attendees, client name, meeting context.

### Step 2: Fetch the Transcript

Read `references/transcript-fetch-patterns.md` for MCP-specific commands and fallback chain.

**Priority order:**
1. **Notion MCP** → `notion-query-meeting-notes` → `notion-fetch` (summary + full transcript in one call)
2. **Granola MCP** → `granola_get_transcript` + `granola_list_participants`
3. **Fellow MCP** → `fellow_get_meeting_transcript` + `fellow_get_meeting_participants`
4. **User text** → use as-is

Also fetch: participant list (for speaker resolution) and any pre-existing notes/summaries (for comparison).

**For each participant, capture these fields** (used by handoff contract and Contacts DB upsert):
- `name` (required)
- `email` (if available from source — Notion meeting invitees, Fellow attendee list)
- `role` / title (if stated in transcript intros or captured by source)
- `company` (inferred from email domain or stated affiliation)
- `is_internal` (true if company matches user's team (configured via `team_org_name` in `workspace.json`))
- `notion_user_id` (resolve team members via the Owner Detection table below)

If a field isn't available, set to `null` — never invent values. The vault's Contacts upsert will populate missing fields from future meetings.

### Step 3: Select Extraction Mode

Present mode options:

| Mode | Passes | Best For | When to Default |
|------|--------|----------|-----------------|
| **Quick** | 1 pass | Short meetings, standups, status updates | Meetings < 30 min |
| **Deep** | 5 passes | Client calls, strategy sessions, complex discussions | Meetings >= 30 min or client meetings |
| **Focused** | 1-2 passes | User wants specific categories only | User says "just action items" etc. |

If user doesn't specify, auto-select:
- Client/prospect meeting → Deep
- Standup → Quick
- Everything else → ask or default to Deep

### Step 4: Run Extraction

#### Meeting Type Detection (ALL modes)

Before any extraction, detect meeting type from participants and language:

| Type | Signals |
|------|---------|
| `client` | External attendees, client company name, project-specific discussion |
| `prospect` | Sales language, discovery questions, qualification criteria |
| `consultation` | Discovery questions, needs assessment, T.M.E. discussion |
| `hiring` | Interview, candidate, portfolio review, rate/availability discussion, developer evaluation, hiring assessment, "looking to hire" |
| `internal` | Only team members, operational/strategic topics |
| `standup` | Short, round-robin format, blockers/progress/plans |
| `strategy` | Long-term planning, market analysis, positioning |
| `1on1` | Two people, feedback, career, personal development |

Meeting type determines which categories to prioritize vs. minimize. See `references/multi-pass-strategy.md` Pass 1 for the adaptive guidance table.

#### Quick Mode

Read `references/extraction-taxonomy.md` for schemas and signal phrases.

Extract all 8 categories in one pass:
1. Detect meeting type
2. Scan transcript for signal phrases across all categories
3. Extract items using schemas from taxonomy reference
4. Score confidence using point-based system (see taxonomy)
5. Format using `templates/meeting-extraction-template.md`

Quick mode accepts lower extraction depth for faster turnaround. Skip dedup pass.

#### Deep Mode (5 Passes)

Read `references/multi-pass-strategy.md` for the complete 5-pass framework.

**Summary:**

| Pass | Name | ORID | What It Extracts |
|------|------|------|------------------|
| 1 | Structural Decomposition | Objective | Topics, speakers, decision points, meeting type |
| 2 | Commitments | Decisional | Action items + to-dos with owners, deadlines, confidence scores |
| 3 | Intelligence | Interpretive | Insights (8 categories), objections, lessons learned, consultation intelligence |
| 4 | Narratives | Reflective | Client stories (SCR), quotes, 3 summary variants |
| 5 | Synthesis & QA | Meta | Cross-reference, dedup, final confidence scores, routing tags |

Read `references/extraction-taxonomy.md` before running Passes 2-4 for signal phrase tables and schemas.

**Critical rules:**
- Run passes sequentially — each pass uses prior pass context
- Never collapse dedup/validation into extraction passes
- Pass 1 context feeds all subsequent passes (meeting type, speaker map, topic structure)
- Every extracted item must include: `source_speaker`, `source_excerpt`, `confidence` (0-100)

#### Focused Mode

| User Request | Passes |
|-------------|--------|
| "Just action items" | 1 + 2 |
| "Insights and patterns" | 1 + 3 |
| "Client stories" | 1 + 4 (narrative) |
| "Summary and actions" | 1 + 2 + 4 (summary) |
| "Objections" | 1 + 3 (objections) |

Always run Pass 1 first for structural context.

### Step 5: Present Results

Read `templates/meeting-extraction-template.md` and format all extracted items using the template structure.

Present to user organized by category. Include:
- Item counts per category
- Confidence distribution (high/medium/low/discarded)
- Routing summary showing where each category goes

Ask: **"Ready to route these outputs? I can send action items to Notion (meeting-reporter) and analytics to the vault (meeting-vault)."**

### Step 6: Write Handoff JSON

**Always write the handoff contract**, regardless of whether downstream skills run immediately. This makes the extraction replayable, survives `/clear` and context compaction, and lets vault/reporter be invoked later without re-processing.

Read `references/handoff-contract.md` for the full schema (v1.0).

**Procedure:**

1. **Ensure directory exists:**
   ```bash
   mkdir -p .claude/handoff/meetings
   ```

2. **Compute slug:** lowercased meeting title, spaces → dashes, non-alphanumeric stripped, max 40 chars.

3. **Generate idempotency keys** for every extractable item before writing. Format: `{slug}_{date}_{category}_{nnn}` where `nnn` is a zero-padded index per category. Example: `halo-foods-q1-qbr_2026-04-22_action_001`. This lets vault/reporter retry safely without creating duplicates on partial-failure retries.

4. **Atomic write** — write to a temp file first, then rename. Never write the final path directly; downstream skills may read mid-write:
   ```bash
   tmp_file=".claude/handoff/meetings/.tmp.$$"
   final_file=".claude/handoff/meetings/{YYYY-MM-DD}_{slug}.json"
   # Write JSON to $tmp_file
   mv "$tmp_file" "$final_file"
   ```
   Include:
   - All 8 extraction categories with idempotency_key per item
   - `participants[]` with all fields from Step 2
   - `pipeline_state` with `extracted: true`, everything else `false`
   - `routing_summary` with counts per destination
   - `contract_version: "0.1.0"` and `generated_at` ISO 8601 timestamp

5. **Atomically update `_latest.json` pointer** (same tmp-then-rename pattern):
   ```bash
   tmp=$(mktemp)
   cp .claude/handoff/meetings/{YYYY-MM-DD}_{slug}.json "$tmp"
   mv "$tmp" .claude/handoff/meetings/_latest.json
   ```

6. **Add to `.gitignore` on first run** (check if `.claude/handoff/meetings/` is already listed; if not, append). Handoff JSON contains verbatim transcript excerpts — privacy-sensitive.

### Step 7: Suggest Next Stages

Based on user confirmation and the handoff written, prepare outputs for downstream skills:

#### To meeting-reporter (operational outputs)
- **Action items** — with owner, deadline, priority, confidence, routing score
- **To-dos** — with suggested owner and category
- **Summaries** — executive, detailed, and client-facing (if applicable)
- **Meeting record update** — mark as Processed in Notion Meetings DB

#### To meeting-vault (analytics outputs)
- **Insights** — categorized, scored, tagged
- **Objections** — with status, severity, resolution
- **Client stories** — SCR format with quality score
- **Lessons learned** — with transferability tags
- **Consultation intelligence** — 5 sub-categories with T.M.E. classification
- **Contacts upsert** — participants written to Contacts DB (new or updated)

#### To meeting-reporter (consultation outputs)
- **Discovery Profile** — structured consultation intelligence for client page (challenges, dream outcome, current efforts, bigger picture, tech stack)

#### To file-factory (if user requests deliverables)
- **PDF** — Meeting report using extraction data
- **PPTX** — Meeting highlights deck (5-8 slides)

**End with an explicit handoff prompt:**

```
Extraction written to `.claude/handoff/meetings/{filename}.json`.

Next stage options:
  1. `/meeting-pipeline` — run vault + reporter in sequence with checkpoints (recommended)
  2. `/meeting-vault` store — save analytics + contacts to vault only
  3. `/meeting-reporter` route — create Notion tasks + summary page only
  4. Stop here — extraction is on disk, resume anytime with `/meeting-pipeline --resume latest`

Which?
```

If downstream skills aren't installed, present the structured extraction as markdown and the JSON path — the extraction is valuable on its own, and users can manually process it later.

---

## 8 Extraction Categories Quick Reference

| # | Category | Items Extracted | Destination | Key Schema Fields |
|---|----------|----------------|-------------|-------------------|
| 1 | Summaries | Executive, detailed, client-facing | meeting-reporter | variant, text |
| 2 | Action Items | Explicit commitments | meeting-reporter → Notion Tasks | action, owner, deadline, priority, confidence |
| 3 | To-Dos | Informal tasks | meeting-reporter → Notion Tasks (low priority) | todo, suggested_owner, category |
| 4 | Insights | Non-obvious intelligence | meeting-vault → Insights DB | insight, category (8 types), why_it_matters |
| 5 | Objections | Pushback and concerns | meeting-vault → Objections DB | objection, raised_by, severity, status |
| 6 | Client Stories | SCR narratives | meeting-vault → Client Stories DB | situation, complication, resolution, story_type |
| 7 | Lessons Learned | Institutional knowledge | meeting-vault → Lessons DB | lesson, why_it_matters, transferable_to |
| 8 | Consultation Intelligence | Discovery/sales intelligence (5 sub-categories). For `hiring` meetings, sub-categories adapt to candidate evaluation (see extraction-taxonomy.md) | meeting-vault → Consultation Notes DB + meeting-reporter → Summary Page Discovery Profile / Candidate Evaluation | content, sub_category, tme_classification |

Full schemas and signal phrase tables: `references/extraction-taxonomy.md`

---

## Action Classification Quick Reference

Every extracted commitment is classified BEFORE confidence scoring. Only `new-task` items get scored.

| Type | Destination |
|------|-------------|
| `new-task` | → Confidence scoring → Notion Tasks DB |
| `existing-update` | → Summary page "Progress & Notes" |
| `client-action` | → Email "Your Next Steps" |
| `conversational` | → Omitted (quick verbal commitments <5 min effort) |
| `strategic` | → Re-routed to Pass 3 as insight |

## Confidence Scoring Quick Reference

Point-based system (0-100) for `new-task` items only. Applied in Pass 2, refined in Pass 5.

| Factor | Points |
|--------|--------|
| Named assignee | +25 |
| Specific deadline | +25 |
| Concrete action verb | +20 |
| Specific deliverable named | +15 |
| Future tense / imperative | +10 |
| Modal verb (must, need to) | +10 |
| Multi-step / requires coordination | +10 |
| Conditional / hypothetical | -30 |
| Past tense reflection | -20 |
| No clear deliverable | -15 |
| Team commitment without single owner | -10 |
| Conversational classifier match | -40 |

**Routing thresholds:** 80+ = auto-create task | 60-79 = create with review flag | 40-59 = summary page "Possible Tasks" | <40 = discard

Other categories use contextual confidence: explicit statement = high, reasonable inference = medium, interpretation required = low. Convert to 0-100 scale: high = 80-100, medium = 50-79, low = 20-49.

---

## Owner Detection

When extracting action items:

| Pattern | Owner Resolution |
|---------|-----------------|
| "Jordan, can you handle..." | Jordan |
| "I'll take care of..." | Speaker's resolved name |
| "We'll send you..." (to client) | "Client: [name]" — flag for email |
| "Someone should..." | "Unassigned" — flag for review |
| "You" directed at someone | That person's resolved name |

Map all names to consistent identifiers. Use participant list from Step 2 as the canonical name source.

---

## Long Transcript Handling

For meetings over 60 minutes or transcripts exceeding context limits:

1. Segment by topic boundaries from Pass 1 (never arbitrary chunks)
2. Process each segment through Passes 2-4 independently
3. Combine all segment outputs
4. Run Pass 5 (Synthesis) on the combined output for cross-segment dedup

---

## Example Invocations

- "Process my latest meeting" → Notion query-meeting-notes (most recent) → Deep mode
- "Process my meeting with Halo Foods from today" → Notion query-meeting-notes (title filter) → Deep mode (client meeting)
- "Process today's meetings" → Notion query-meeting-notes (date filter) → batch Deep mode
- "Just grab action items from the standup" → Fetch → Focused mode (Pass 1 + 2)
- "Analyze this transcript for insights" → User text → Focused mode (Pass 1 + 3)
- "Full analysis of the strategy session" → Fetch → Deep mode (all 5 passes)
- "Process the interview with [candidate name]" → Fetch → Deep mode (hiring type auto-detected)
- "Evaluate the agency call with [company]" → Fetch → Deep mode (hiring/agency sub-mode)
- [user pastes transcript text] → Use directly → Ask mode preference
