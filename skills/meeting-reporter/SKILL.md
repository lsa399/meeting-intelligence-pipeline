---
name: meeting-reporter
description: >
  DISTRIBUTE meeting intelligence — the operational output layer of the Meeting
  Intelligence Pipeline. Consumes the handoff JSON from meeting-processor.

  Three modes: Route (push action items to Notion Tasks + create summary page under
  client), Report (generate PDF reports and PPTX decks via file-factory), Email (draft
  client recaps and follow-ups with optional vault context for continuity).

  Use when: (1) route action items to Notion Tasks, (2) draft a client recap email,
  (3) create a meeting summary page in Notion, (4) generate a PDF report or PPTX deck
  from meeting data, (5) push extracted results to client dashboards, (6) write a
  prospect follow-up email, (7) distribute meeting deliverables.

  Do NOT use when: (a) user wants to EXTRACT from a transcript — use meeting-processor
  first; (b) user wants to STORE analytics (insights, objections, stories, lessons) —
  use meeting-vault; (c) user wants to QUERY the vault or find patterns — use
  meeting-vault; (d) user wants the full end-to-end flow — use /meeting-pipeline.

  Trigger verbs (owned by this skill): route, distribute, push-to-notion, email,
  recap, draft-email, create-tasks, generate-pdf, generate-deck, send-summary,
  client-follow-up. Avoid triggering on bare "meeting" — other pipeline skills use that.
---

# Meeting Reporter

Distribute processed meeting intelligence to Notion, email, and professional documents. This is the operational output layer of the Meeting Intelligence system.

## Prerequisites

- **Notion MCP** installed and authenticated (for Route and Report modes):
  `claude mcp add --transport http --scope user notion https://mcp.notion.com/mcp`
- **Meeting-processor output** — extraction with action items, summaries, insights, and confidence scores
- **file-factory skill** — required for Report mode (PDF/PPTX generation). Not needed for Route or Email.
- **For Route mode**: Tasks, Meetings, and Topics databases in Notion workspace

## Reference Files

Read these per mode — do not load all upfront:

| File | Read When | Content |
|------|-----------|---------|
| `references/notion-routing.md` | Route mode (Step 3), first-run DB discovery | Tasks schema, owner resolution, rate limits, summary page creation, idempotency key property |
| `templates/notion-summary-template.md` | Route mode (Step 5) | Notion page block structure for summary pages |
| `references/email-templates.md` | Email mode (Step 2) | 4 email variants, content filtering, confidence handling, meeting-type mapping |
| `templates/client-email-template.md` | Email mode (Step 3) | Fill-in-the-blanks email body with tone calibration |
| `references/file-factory-integration.md` | Report mode (Step 2) | PDF/PPTX structures, defaults, prompt templates for file-factory |
| `../meeting-processor/references/handoff-contract.md` | All modes (Step 1) | Handoff JSON schema v0.1.0 — required for validation on consume |

---

## Mode Detection

Determine the mode from the user's request:

| Mode | Signal Phrases | Output |
|------|---------------|--------|
| **Route** | "route these", "push to Notion", "create tasks", "update Notion", "route all", "send to Notion", "create summary page" | Notion tasks + summary page |
| **Report** | "meeting report", "create PDF", "meeting deck", "PPTX", "generate report", "document this meeting", "meeting slides" | PDF and/or PPTX via file-factory |
| **Email** | "email client", "draft recap", "send summary email", "client follow-up", "prospect email", "write follow-up" | Markdown email draft |

**Combined signals** — users may request multiple modes:
- "Route and email" → Run Route, then Email
- "Route everything and generate a report" → Run Route, then Report
- "Full distribution" → Run all three: Route → Email → Report

If ambiguous, ask: **"Would you like me to route to Notion, generate a report, or draft an email?"**

---

## Route Workflow

### Step 1: Load Handoff JSON

Route mode consumes the handoff JSON written by meeting-processor.

**Discovery priority:**

1. Explicit path argument (`/meeting-reporter route @path/to/file.json`)
2. Conversation context — if processor ran recently, use that handoff
3. Latest pointer — `.claude/handoff/meetings/_latest.json`
4. Interactive fallback — prompt user to provide path or run `/meeting-processor` first

**Version check** (fail loud on mismatch):

```
Parse contract_version from handoff
If not "0.1.x": reject with clear error and stop.
```

**Expected fields** (validated):
- `meeting.title`, `meeting.date`, `meeting.type`
- `action_items[]` — each with `idempotency_key`
- `todos[]`
- `summaries.executive`, `summaries.detailed_by_topic`, optionally `summaries.client_facing`
- `participants[]` — for owner resolution
- `pipeline_state.extracted === true`

If a `.vaulted.json` sidecar exists (meeting-vault already ran), load it too — Route can reference vault page IDs in the summary page for cross-linking.

If no handoff found, prompt: "No meeting-processor handoff found. Run `/meeting-processor` first, or provide a path with `@path/to/file.json`."

### Step 2: Confirm Before Routing (Classification-Aware)

Present items grouped by classification first, then by confidence within the task category. This shows the user HOW MANY actual tasks will be created vs how many items were extracted total.

**Present classification-first breakdown:**
```
Ready to route:

NEW TASKS (creating in Notion):
- [N] high-confidence (auto-create, score 80+)
- [N] review-flagged (need your confirmation, score 60-79)

INCLUDED IN SUMMARY PAGE (not standalone tasks):
- [N] progress updates on existing work (existing-update)
- [N] possible tasks (confidence 40-59, for your review)
- [N] client actions (for email "Your Next Steps")

ROUTED TO VAULT:
- [N] strategic items (re-classified as insights)

FILTERED OUT:
- [N] conversational items (quick verbal commitments)
- [N] low-confidence items (<40)

Create [N] tasks + 1 summary page? ("route" to proceed, or review details)
```

**For review-flagged items (60-79):** Show title + owner + key detail so the user can approve/reject individually.

**Fast path:** If user says "route all" or "route", bypass per-item confirmation and create all tasks scoring 60+. Items scoring 40-59 always go to summary page "Possible Tasks" — never auto-created.

### Step 3: Create Tasks in Notion

Read `references/notion-routing.md` for the Tasks schema and creation template.

**Execution order:**
1. Discover Tasks, Meetings, Topics, and Projects database IDs (if not cached) via `notion-search`
2. Resolve Meeting page_id by title + date
3. Resolve Client Hub page_id by name
4. **Resolve Project page_id** — search Projects DB for the project related to this client/meeting. Set the `Project` relation on the Meeting entry so it appears in the Project's `Meetings` column.
5. **Idempotency check:** For each action item/to-do, query Tasks DB for existing pages with matching `Idempotency Key` property. If found → skip, log as "already-routed". If not found → proceed to create.
6. Create pages in Tasks DB — one per action item and to-do. **Always include `Idempotency Key` property** set to the item's idempotency_key from the handoff.
7. **Wait 500ms between each `notion-create-pages` call** (rate limit)

**Prerequisite:** Tasks DB must have an `Idempotency Key` rich_text property. The `/meeting-setup` wizard provisions this. If missing, Route mode warns once and proceeds without idempotency protection (with a clear log message so user can add it).

**For each task, set these properties per the schema in `references/notion-routing.md`:**
- `Name` — verb-phrase action description
- `Owner` — person-type UUID(s) resolved from the owner resolution table
- `Priority` — mapped from confidence score (80-100 → High, 60-79 → Medium). Items scoring <60 don't create standalone tasks.
- `Due Date` — if extracted from transcript; otherwise default to meeting date + 7 days

### Step 4: Handle Owner Resolution

Map each action item's owner to a Notion user UUID using the resolution table in `references/notion-routing.md`:
- Named team members → resolve to UUID via `team_members[]` in `workspace.json`
- Partner references → resolve from participant list to UUID
- Client contacts → omit Owner (clients don't have Notion UUIDs), flag for manual assignment
- Unassigned → assign to ALL team members from `workspace.json` so the task appears on everyone's dashboard

### Step 5: Create Summary Page

Read `templates/notion-summary-template.md` for the block structure.

1. Find client page via `notion-search`
2. Create child page with properties (Meeting, Client, Date, Type)
3. Add content blocks: Executive Summary → Key Decisions → Action Items table → Progress & Notes (if classified items present) → Next Steps → Discussion Highlights (toggles) → Discovery Profile (if consultation intelligence present) → Source Meeting link
4. If client page not found: create at workspace root, flag in output

### Step 6: Update Meeting Record

Mark the source meeting as processed:
- Set `Processed: true`
- Set `Summary` to first 200 chars of executive summary
- Set `Tasks Created` to count of tasks created
- Set `Project` relation to the resolved Project page (so meeting appears in Project's Meetings column)

### Step 7: Write Routed State + Report Results

**Write `.routed.json` sidecar** next to the handoff at `.claude/handoff/meetings/{slug}.routed.json`. Atomic write (tmp-then-rename). Records created task IDs + summary page URL — consumed by Email mode and the pipeline orchestrator.

Schema per `../meeting-processor/references/handoff-contract.md` → "Schema — Routed State (v0.1.0)".

**Also update the primary handoff JSON** `pipeline_state.routed = true` (atomic re-write).

**Report to user:**

```
## Route Complete

| Category | Created | Idempotent Skip | Linked |
|----------|---------|-----------------|--------|
| Action Items | [n] | [n already-routed] | [n] with Meeting, [n] with Client |
| To-Dos | [n] | [n] | [n] with Meeting, [n] with Client |
| Discovery Profile | [n] items | — | Included in Summary Page |
| Summary Page | 1 | — | Under [Client Name] |

Meeting record updated: Processed = true
Routed state → `.claude/handoff/meetings/{slug}.routed.json`

[Any warnings: unlinked items, skipped items, rate limit retries]
```

**Suggest next steps based on meeting type:**
- Client/prospect meeting → "Draft a client recap email?" (→ Email mode)
- Strategy meeting → "Generate a report for distribution?" (→ Report mode)
- Any meeting → "Store insights and contacts in the vault?" (→ meeting-vault, if not already done — check `pipeline_state.vaulted`)

---

## Report Workflow

### Step 0: Load Handoff JSON

Same discovery + validation as Route Step 1. Report mode needs all extraction categories including insights and client stories. If `.vaulted.json` is present, optionally enrich the report with cross-meeting context (patterns, prior stories).

### Step 1: Determine Document Type

| User Request | Output |
|-------------|--------|
| "PDF report" / "meeting report" | PDF only |
| "Meeting deck" / "PPTX" / "slides" | PPTX only |
| "Consultation brief" / "discovery brief" | PDF with 5-category consultation structure |
| "Full report" / "report and deck" | Both PDF + PPTX (multi-document suite) |
| Unspecified | Ask: "PDF report, PPTX deck, or both?" |

### Step 2: Prepare Content

Read `references/file-factory-integration.md` for section structures and meeting-type adjustments.

Extract and organize content from meeting-processor output into the appropriate document structure:
- **PDF**: Cover → Executive Summary → Key Decisions → Action Items → Discussion by Topic → Insights → Next Steps → Appendix
- **PPTX**: Title → Executive Summary → Key Decisions → Action Items → Insights → (Client Stories) → Next Steps → (Appendix)

Apply meeting-type slide adjustments (e.g., standup = minimal 3-slide deck).

### Step 3: Chain to File Factory

Construct a natural language prompt using the templates in `references/file-factory-integration.md` and pass to file-factory.

**Defaults:** Level 4 complexity, Light theme, professional palette (#1F4E79 / #059669 / #1F2937).

For multi-document suites, apply reading order prefixes:
- `01_[Title]_Report.pdf`
- `02_[Title]_Highlights.pptx`

### Step 4: Confirm Delivery

```
## Report Complete

| # | File | Format | Pages/Slides |
|---|------|--------|-------------|
| 01 | [filename].pdf | PDF Report | [n] pages |
| 02 | [filename].pptx | PPTX Deck | [n] slides |

Output: [directory path]
```

---

## Email Workflow

### Step 0: Load Handoff JSON + Optional Vault Context

Same discovery + validation as Route Step 1.

**Vault context enrichment (optional but recommended for client/prospect emails):**

If `.vaulted.json` exists AND the Contacts DB is available, enrich the email with continuity signals:

1. Look up each recipient in Contacts DB → get Meeting Count and Last Seen
2. Query Objections DB for unresolved objections from this client (prior meetings)
3. Query Tasks DB for any prior tasks where this client appears as owner/client-facing that are still open

Include a short "continuity block" in the email's internal footer (not sent to client):

```
[Internal — traceability only]
- Last met Paula: 2026-03-15 (40 days ago)
- Open objections from prior meetings: 2
- Outstanding commitments we made: 1 (pricing proposal — overdue by 5 days)
```

This lets the user catch gaps before sending (e.g. "we promised X last time, did we do it?"). Do not include these signals in the client-facing email body — they stay internal.

### Step 1: Auto-Select Variant

Read `references/email-templates.md` for variant details and meeting-type mapping.

| Meeting Type | Default Variant | Notes |
|-------------|----------------|-------|
| `client` | Client Recap | Always appropriate |
| `prospect` | Prospect Follow-Up | Critical for pipeline |
| `internal` | Internal Summary | Skip if routine |
| `standup` | *Skip* | Suggest only if blockers found |
| `strategy` | Executive Brief | Skip if no decisions |
| `1on1` | *Skip* | Generate only if requested |

If default is *Skip*, inform user: "[Meeting type] meetings don't usually need email follow-ups. Want me to generate one anyway?"

### Step 2: Filter Content for Audience

Apply content filtering rules from `references/email-templates.md`:
- **Client-facing** (Client Recap, Prospect Follow-Up): Exclude internal pricing, competitive intel, internal debates, items < 50 confidence
- **Internal** (Internal Summary, Executive Brief): Full transparency, include confidence scores and review flags

**Confidence language for client-facing emails:**
- 80-100: Firm language — "We will...", "We confirmed..."
- 50-79: Softer language — "We're working toward...", "The tentative plan is..."

### Step 3: Generate Draft

Read `templates/client-email-template.md` for the fill-in-the-blanks structure.

Fill in all placeholders from meeting-processor output:
- Subject line (by meeting type)
- Opening and closing (by tone calibration)
- Key Takeaways (from executive summary + decisions)
- Our Commitments (action items where owner = our team)
- Your Next Steps (action items where owner = client)
- Timeline (key dates from action items)

Append internal traceability footer (not for sending).

### Step 4: Present for Review

```
## Email Draft — [Variant Name]

**To:** [Client contact / Team / Leadership]
**Subject:** [Subject line]

[Full email body]

---
[Traceability footer]
```

**Ask:** "Ready to send, or would you like to edit? I can adjust tone, add/remove items, or switch to a different variant."

---

## First-Run Setup

If database IDs are not cached and Route mode is requested:

1. **Discover databases**: Run `notion-search` for Tasks, Meetings, Topics DB
2. **Report findings**:
   - Found: list database names and IDs
   - Missing: list which databases need to be created
3. **Guide creation**: For missing databases, provide the property schema from `references/notion-routing.md`
4. **Verify relations**: Check that Meeting and Client relation properties can resolve

---

## Meeting-Type-Aware Behavior

Summary of how all 3 modes adapt based on meeting type:

| Meeting Type | Route | Report | Email |
|-------------|-------|--------|-------|
| `client` | Full routing + Discovery Profile in Summary Page | Full report + client stories | Client Recap (auto-suggest) |
| `prospect` | Focus on follow-ups + Discovery Profile in Summary Page | Slides: alignment + next steps | Prospect Follow-Up (auto-suggest) |
| `consultation` | Discovery Profile in Summary Page + follow-up tasks | Consultation Brief (5-category PDF) | Prospect Follow-Up (auto-suggest) |
| `hiring` | Follow-up tasks + Candidate Evaluation in Summary Page | Full summary with Candidate Evaluation | Skip (generate Candidate Follow-Up if requested) |
| `internal` | All items, no client actions | Full report, skip client stories | Internal Summary |
| `standup` | Blockers = high priority | Minimal 3-slide deck | Skip (suggest if blockers) |
| `strategy` | Decisions = high priority | Full report + strategic implications | Executive Brief |
| `1on1` | Feedback + development goals | Minimal deck | Skip (generate if requested) |

---

## Example Invocations

**Route mode:**
- "Route these meeting results to Notion" → Route workflow with confirmation
- "Route all, skip confirmation" → Route workflow, fast path
- "Push just the action items to Notion" → Route workflow, filtered to action items only

**Report mode:**
- "Create a PDF report from this meeting" → Report workflow, PDF only
- "Generate a meeting deck" → Report workflow, PPTX only
- "Full report and deck" → Report workflow, both with reading order

**Email mode:**
- "Draft a recap email for the client" → Email workflow, Client Recap variant
- "Write a follow-up for the prospect" → Email workflow, Prospect Follow-Up variant
- "Send an executive brief" → Email workflow, Executive Brief variant

**Combined:**
- "Route everything and draft a client email" → Route workflow → Email workflow
- "Full distribution" → Route → Email → Report (all three)
- "Route and generate a report" → Route workflow → Report workflow
