# Notion Vault Database Schema

Exact property types, creation templates, and relation resolution for the 6 vault databases. All writes use `notion-create-pages`; all reads use `notion-query-database-view` or `notion-search`.

---

## Database Discovery

On first run (or when database IDs are unknown), discover vault databases by name:

```
notion-search: { query: "Insights" }
notion-search: { query: "Objections" }
notion-search: { query: "Client Stories" }
notion-search: { query: "Lessons Learned" }
notion-search: { query: "Patterns" }
notion-search: { query: "Consultation Notes" }
notion-search: { query: "Contacts" }
```

**Important:** `notion-search` does NOT support the `filter` parameter. Check the `type` field in returned results to distinguish databases from pages.

**Discovered IDs are workspace-specific** — they live in `~/.claude/meeting-intelligence/workspace.json` under `notion.databases.<name>`. Schema: `meeting-setup/references/workspace-config.md`.

Expected config keys (populated by `/meeting-setup`):

| Database | Config path |
|----------|------|
| Insights | `notion.databases.insights` |
| Objections | `notion.databases.objections` |
| Client Stories | `notion.databases.client_stories` |
| Lessons Learned | `notion.databases.lessons_learned` |
| Patterns | `notion.databases.patterns` |
| Consultation Notes | `notion.databases.consultation_notes` |
| Contacts | `notion.databases.contacts` |

Each entry has `database_id` (for search/fetch), `data_source_id` (for create-pages), and `has_idempotency_key` (boolean).

**Important:** The `notion-create-pages` tool requires **Data Source IDs** (collection:// format), NOT Database IDs. Use Database IDs for `notion-search` and `notion-fetch`.

**If a database is NOT found:**
1. Inform user: "I couldn't find the [Name] database in your Notion workspace."
2. Offer to create it via `notion-create-database` with the schema from this reference doc.
3. After creation, discover the data source ID from the tool response and update this file.

Cache discovered database IDs in conversation context for subsequent operations.

---

## 1. Insights Database

Stores non-obvious intelligence extracted from meetings — market signals, product feedback, process observations.

### Properties

| Property | Notion Type | Values / Format |
|----------|-------------|-----------------|
| Title | title | Clear, actionable insight statement |
| Category | select | `market`, `product`, `process`, `client`, `team`, `financial`, `strategic`, `technical` |
| Confidence | select | `high`, `medium`, `low` |
| Source Quote | rich_text | Verbatim transcript excerpt (max 2000 chars) |
| Why It Matters | rich_text | 1-2 sentences on significance |
| Meeting | text | Meeting title + date (human-readable string) |
| Client | text | Client name (human-readable string) |
| Tags | multi_select | Freeform keywords for cross-meeting search |
| Processed Date | date | ISO 8601 date of extraction |

### Creation Template

```
notion-create-pages with parent: { data_source_id: "{insights_data_source_id}" }

Properties (SQLite format for Notion MCP):
  "Title":            "<insight_statement>"
  "Category":         "<market|product|process|client|team|financial|strategic|technical>"
  "Confidence":       "<high|medium|low>"
  "Source Quote":     "<source_excerpt>"
  "Why It Matters":   "<why_it_matters>"
  "Meeting":          "<meeting_title> — <YYYY-MM-DD>"
  "Client":           "<client_name>"
  "date:Processed Date:start": "<YYYY-MM-DD>"
  # SKIP "Tags" — multi_select has no predefined options; Notion rejects freeform values
```
```

---

## 2. Objections Database

Tracks pushback, concerns, and resistance across meetings. Enables pattern detection of recurring objections.

### Properties

| Property | Notion Type | Values / Format |
|----------|-------------|-----------------|
| Title | title | Clear statement of the concern |
| Raised By | rich_text | Person name or role |
| Context | rich_text | What prompted the objection |
| Resolution | rich_text | How addressed, or "Unresolved" |
| Status | select | `resolved`, `unresolved`, `deferred` |
| Severity | select | `blocking`, `significant`, `minor` |
| Meeting | text | Meeting title + date (human-readable string) |
| Client | text | Client name (human-readable string) |
| Processed Date | date | ISO 8601 date of extraction |

### Creation Template

```
notion-create-pages with parent: { data_source_id: "{objections_data_source_id}" }

Properties (SQLite format for Notion MCP):
  "Title":            "<objection_statement>"
  "Raised By":        "<person_or_role>"
  "Context":          "<context>"
  "Resolution":       "<resolution_or_Unresolved>"
  "Status":           "<resolved|unresolved|deferred>"
  "Severity":         "<blocking|significant|minor>"
  "Meeting":          "<meeting_title> — <YYYY-MM-DD>"
  "Client":           "<client_name>"
  "date:Processed Date:start": "<YYYY-MM-DD>"
```
```

---

## 3. Client Stories Database

SCR-structured narratives for proposals, case studies, marketing, and training.

### Properties

| Property | Notion Type | Values / Format |
|----------|-------------|-----------------|
| Title | title | Descriptive story title |
| Client | text | Client name (human-readable string) |
| Situation | rich_text | Starting state (max 2000 chars) |
| Complication | rich_text | What changed / challenge (max 2000 chars) |
| Resolution | rich_text | How resolved / outcome (max 2000 chars) |
| Story Type | select | `success`, `challenge`, `transformation`, `testimonial` |
| Usable In | multi_select | `proposal`, `case-study`, `marketing`, `training` |
| Key Quote | rich_text | Direct quote that captures the story |
| Metrics | rich_text | Numbers, percentages, timeframes |
| Meeting | text | Meeting title + date (human-readable string) |
| Processed Date | date | ISO 8601 date of extraction |

### Creation Template

```
notion-create-pages with parent: { data_source_id: "{client_stories_data_source_id}" }

Properties (SQLite format for Notion MCP):
  "Title":            "<story_title>"
  "Client":           "<client_name>"
  "Situation":        "<situation>"
  "Complication":     "<complication>"
  "Resolution":       "<resolution>"
  "Story Type":       "<success|challenge|transformation|testimonial>"
  "Usable In":        "<proposal>, <case-study>"
  "Key Quote":        "<quote>"
  "Metrics":          "<metrics>"
  "Meeting":          "<meeting_title> — <YYYY-MM-DD>"
  "date:Processed Date:start": "<YYYY-MM-DD>"
```
```

---

## 4. Lessons Learned Database

Institutional knowledge — what worked, what didn't, and why. Emphasizes double-loop learning (the "why" behind decisions).

### Properties

| Property | Notion Type | Values / Format |
|----------|-------------|-----------------|
| Title | title | Clear lesson statement |
| Why It Matters | rich_text | Impact and significance |
| Transferable To | multi_select | Contexts where this lesson applies |
| Tags | multi_select | Keywords for cross-meeting search |
| Meeting | text | Meeting title + date (human-readable string) |
| Processed Date | date | ISO 8601 date of extraction |

### Creation Template

```
notion-create-pages with parent: { data_source_id: "{lessons_data_source_id}" }

Properties (SQLite format for Notion MCP):
  "Title":            "<lesson_statement>"
  "Why It Matters":   "<why_it_matters>"
  "Meeting":          "<meeting_title> — <YYYY-MM-DD>"
  "date:Processed Date:start": "<YYYY-MM-DD>"
  # SKIP "Transferable To" and "Tags" — multi_select has no predefined options; Notion rejects freeform values
```
```

---

## 5. Patterns Database

Cross-meeting patterns detected by analysis algorithms. Created and updated automatically; reviewed by user.

### Properties

| Property | Notion Type | Values / Format |
|----------|-------------|-----------------|
| Title | title | Pattern description |
| Type | select | `recurring-topic`, `recurring-objection`, `client-trend`, `insight-cluster` |
| Related Meetings | text | Meeting titles + dates (comma-separated, human-readable) |
| Occurrence Count | number | Times observed (integer, format: number) |
| Confidence | select | `high`, `medium`, `low` |
| Status | select | `active`, `resolved`, `monitoring` |
| Notes | rich_text | Analysis notes, related items, recommended actions |
| First Seen | date | When pattern was first detected |
| Last Updated | date | Most recent observation date |

### Creation Template

```
notion-create-pages with parent: { data_source_id: "{patterns_data_source_id}" }

Properties (SQLite format for Notion MCP):
  "Title":            "<pattern_description>"
  "Type":             "<recurring-topic|recurring-objection|client-trend|insight-cluster>"
  "Related Meetings": "<meeting_title_1> — <date1>, <meeting_title_2> — <date2>"
  "Occurrence Count": <integer>
  "Confidence":       "<high|medium|low>"
  "Status":           "active"
  "Notes":            "<analysis_notes>"
  "date:First Seen:start":    "<YYYY-MM-DD>"
  "date:Last Updated:start":  "<YYYY-MM-DD>"
```
```

---

## 6. Consultation Notes Database

Stores discovery/sales intelligence from consultation, prospect, and client meetings — structured around a configurable 5-category consultation framework (Primary Challenges with T.M.E. classification, Dream Outcome, Current Efforts, Bigger Picture, Tech Stack).

### Properties

| Property | Notion Type | Values / Format |
|----------|-------------|-----------------|
| Title | title | The intelligence captured (clear statement) |
| Sub-Category | select | `challenges`, `dream-outcome`, `current-efforts`, `bigger-picture`, `tech-stack` |
| TME Classification | rich_text | `Time`, `Money`, or `Energy` — only populated for `challenges` sub-category |
| Details | rich_text | Extended context, specific examples, verbatim quotes (max 2000 chars) |
| Confidence | select | `high`, `medium`, `low` |
| Meeting | text | Meeting title + date (human-readable string) |
| Client | text | Client name (human-readable string) |
| Processed Date | date | ISO 8601 date of extraction |

### Creation Template

```
notion-create-pages with parent: { data_source_id: "{consultation_notes_data_source_id}" }

Properties (SQLite format for Notion MCP):
  "Title":            "<intelligence_statement>"
  "Sub-Category":     "<challenges|dream-outcome|current-efforts|bigger-picture|tech-stack>"
  "TME Classification": "<Time|Money|Energy>"    ← only for challenges; omit for other sub-categories
  "Details":          "<extended_context_and_quotes>"
  "Confidence":       "<high|medium|low>"
  "Meeting":          "<meeting_title> — <YYYY-MM-DD>"
  "Client":           "<client_name>"
  "date:Processed Date:start": "<YYYY-MM-DD>"
```
```

**Note:** The Consultation Notes database was created on 2026-02-26 under the Meeting Intelligence Vault parent page. Data Source ID: `{consultation_notes_data_source_id}`.

---

## 7. Contacts Database

Tracks everyone who appears in meetings — external clients, prospects, agency candidates, team members. Enables queries like "who from Halo Foods have we met with?" and powers email personalization in meeting-reporter.

Contacts are **upserted** (create-or-update) on every meeting store — not created fresh each time. First sighting creates the record; subsequent sightings update Last Seen + Meeting Count + append the Meeting relation.

### Properties

| Property | Notion Type | Values / Format |
|----------|-------------|-----------------|
| Name | title | Full name |
| Email | email | Primary email (upsert key — use this first for matching) |
| Company | rich_text | Company name (human-readable string; use Client field below for Topics relation if company is a known client) |
| Client | text | If contact belongs to a known client, the client name as human-readable string (mirrors Meeting/Client text pattern from other vault DBs) |
| Role | rich_text | Job title / role |
| Is Internal | checkbox | `__YES__` for team members, `__NO__` for external |
| Meeting Count | number | Total meetings attended (incremented on upsert) |
| First Seen | date | First meeting attended (ISO 8601) |
| Last Seen | date | Most recent meeting attended (ISO 8601) |
| Meetings | text | Pipe-delimited list of meeting titles+dates. Use relation to Meetings DB in v1.1+ if preferred. |
| Notion User ID | rich_text | If internal team member with a Notion account, the UUID for Owner field population |
| Notes | rich_text | Freeform notes (context, preferences, rapport notes) |
| Tags | multi_select | Freeform — populate via UI first (Notion multi_select gotcha) |
| Status | select | `active`, `archived`, `do-not-contact` — default `active` |

### Creation Template (New Contact)

```
notion-create-pages with parent: { data_source_id: "<contacts_data_source_id>" }

Properties (SQLite format for Notion MCP):
  "Name":                 "<full_name>"
  "email:Email":          "<email_or_omit>"
  "Company":              "<company_name>"
  "Client":               "<client_name_if_known_else_omit>"
  "Role":                 "<role_or_omit>"
  "Is Internal":          "<__YES__|__NO__>"
  "Meeting Count":        1
  "date:First Seen:start": "<meeting_date_YYYY-MM-DD>"
  "date:Last Seen:start":  "<meeting_date_YYYY-MM-DD>"
  "Meetings":             "<meeting_title> — <YYYY-MM-DD>"
  "Notion User ID":       "<uuid_if_internal_else_omit>"
  "Status":               "active"
  # SKIP "Tags" — multi_select rejects undefined options
```

### Update Template (Existing Contact)

When contact already exists (matched by email or name):

```
notion-update-page: {
  page_id: "<existing_contact_page_id>",
  command: "update_properties",
  properties: {
    "Meeting Count":         <prev_count + 1>,
    "date:Last Seen:start":  "<meeting_date_YYYY-MM-DD>",
    "Meetings":              "<prev_meetings> | <new_meeting_title> — <YYYY-MM-DD>"
  }
}
```

**Only update** Meeting Count, Last Seen, and Meetings — do NOT overwrite Role/Company/Email/Notes unless they were previously empty. Users may have manually enriched these fields.

### Upsert Matching Algorithm

For each participant in the handoff JSON:

1. **Match by email** (if present in participant record):
   ```
   notion-query-database-view on Contacts DB
   filter: Email equals <participant.email>
   ```
   If exactly one match → update that record.

2. **Match by exact name** (fallback if no email or no email match):
   ```
   notion-search on Contacts DB for "<participant.name>"
   ```
   If exactly one match → update.

3. **Ambiguous matches** (multiple candidates):
   - Prefer the one with matching Company field
   - If still ambiguous: create new record, flag in output "ambiguous — review manually"

4. **No match** → create new record.

### First-Run Setup

If the Contacts DB does NOT exist in the user's workspace:

1. Inform user: "I couldn't find a Contacts database. Create one to enable contact tracking across meetings?"
2. If yes: Use `notion-create-database` with the schema above, parent = Meeting Intelligence Vault page
3. Record the new database ID and data source ID in conversation context
4. Proceed with contact upsert for the current meeting (all participants are "new")

If user declines: skip contact upsert for this run; other vault stores proceed normally. Handoff JSON still records participants — can be re-run later.

---

## Text Field Population

The Meeting and Client fields in all vault databases are **text type** (not relations). This means:
- No page ID resolution needed — just set the human-readable name/title as a string
- No clickable links in Notion, but avoids relation resolution failures
- Consistent format enables text-based searching and filtering

### Meeting Field Format

Use a consistent format: `<Meeting Title> — <YYYY-MM-DD>`

Example: `"Halo Foods Q1 QBR — 2026-01-15"`

### Client Field Format

Use the client's display name: `<Client Name>`

Example: `"Halo Foods"`

### Benefits Over Relations

- **No discovery step needed** — don't need to resolve Meeting/Client page IDs before writing
- **No graceful degradation needed** — text fields always succeed
- **Searchable** — Notion full-text search and database filters work on text fields
- **Faster writes** — skip the Meeting/Client lookup calls, reducing API calls and rate limit risk

---

## Rich Text Constraints

Notion rich_text blocks have a **2000 character limit** per block.

### Truncation Strategy

If content exceeds 2000 characters:
1. Truncate to 1990 characters
2. Append "... [truncated]"
3. For Client Stories with long SCR components: prioritize Resolution, then Situation, then Complication
4. For Source Quotes: truncate from the end, preserving the opening of the quote

### Multi-Block Strategy (for page content, not properties)

If storing extended content as page children (not database properties):
- Split at sentence boundaries
- Each block under 2000 characters
- Use `notion-append-block-children` for additional content blocks

---

## Known Gotchas

### Multi-Select Fields With Empty Options
The `Tags` field (Insights DB, Lessons Learned DB) and `Transferable To` field (Lessons Learned DB) are `multi_select` type but have **no predefined options** in Notion. Notion rejects values not in the options list.

**Workaround:** Omit Tags and Transferable To properties when creating pages. These fields can be populated manually in Notion after creation (Notion auto-creates options when you type them in the UI).

**Permanent fix:** Add frequently-used options to these fields via the Notion UI, then update the schemas here.

### Database IDs vs Data Source IDs
The `notion-create-pages` tool requires **data source IDs** (collection:// format), NOT database IDs. Database IDs are used for `notion-search` and `notion-fetch`. See the discovery table above for both ID types. Using the wrong ID type causes silent creation failures.
