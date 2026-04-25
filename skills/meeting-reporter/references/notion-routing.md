# Notion Routing Reference

Core operational reference for Route mode. Covers database discovery, task creation, summary pages, and meeting record updates. All writes use `notion-create-pages`; all reads use `notion-query-database-view` or `notion-search`.

---

## Database Discovery

On first run (or when database IDs are unknown), discover required databases by name:

```
notion-search: { query: "Tasks" }        — Tasks DB
notion-search: { query: "Meetings" }     — Meetings DB (in Meeting Intelligence Vault)
notion-search: { query: "Client Hubs" }  — Client Hubs DB
notion-search: { query: "Projects" }     — Projects DB (for meeting → project linking)
```

**Discovered IDs are workspace-specific** — do not hardcode. Read them from `~/.claude/meeting-intelligence/workspace.json` under `notion.databases.<name>.data_source_id`. Schema: `meeting-setup/references/workspace-config.md`.

Example lookup names the skill uses:
- Tasks data source → `notion.databases.tasks.data_source_id`
- Meetings → `notion.databases.meetings.data_source_id`
- Topics (where clients live) → `notion.databases.topics.data_source_id`
- Projects → `notion.databases.projects.data_source_id`
- Areas → `notion.databases.areas.data_source_id`

If `workspace.json` is missing or lacks an expected key, abort and tell the user to run `/meeting-setup`.

**If a database is NOT found:**
1. Inform user: "I couldn't find the [Name] database in your Notion workspace."
2. Provide the property schema so they can create it manually.
3. Notion MCP cannot create databases — only pages within existing databases.
4. After user creates it, re-run discovery.

Cache discovered database IDs in conversation context for subsequent operations.

---

## Workspace Structure — Client Pages

Clients live as **Topic pages** in the Topics DB, related to the Clients **Area** via the `Areas` property:

| Entity | Config path in `workspace.json` | Purpose |
|--------|------|---------|
| Clients Area page | `notion.clients_area_page_id` | Container — shows ACTIVE/PROSPECT/LOST views |
| Topics DB | `notion.databases.topics.data_source_id` | Master DB — each client is a Topic with Status property |
| Client Hubs DB | `notion.databases.client_hubs.data_source_id` (optional) | For Task relations only — never route content here |

**Candidates** are also Topic pages in Topics DB, related to a **Hiring Area** (mirrors the Clients Area pattern). Search by candidate name with `data_source_url` scoped to Topics DB. For hiring meetings, the summary page is created under the candidate's Topic page, same pattern as client meetings.

**To find a client or candidate page**, always search within the Topics DB:
`notion-search: { query: "<client_name>", data_source_url: "<topics_data_source_id_from_workspace_json>" }`

Pick the page with the exact title match (typically first result). The Topic page has a `Status` property: `ACTIVE`, `PROSPECT`, `LOST`, `COMPLETED`.

This is where Summary Pages are written. Discovery Profiles are included as a section within each Summary Page (not written separately to the client page).

---

## Tasks Database Schema (Actual)

The primary destination for action items and to-dos. The DB is named "Tasks" (not "Master Tasks").

### Properties

| Property | Notion Type | Values / Format | Notes |
|----------|-------------|-----------------|-------|
| Name | title | Verb-phrase action description | Required |
| Owner | **person** | JSON array of Notion user UUIDs | NOT select — requires user IDs |
| Due Date | date | ISO 8601 date, or omit if TBD | Use expanded `date:Due Date:start` |
| Do Date | date | ISO 8601 date+time for time-blocking | Use `date:Do Date:start`, `date:Do Date:end`, `date:Do Date:is_datetime: 1` |
| My Day | checkbox | `__YES__` / `__NO__` | Daily priority flag — manual or AI-set. Do NOT auto-set from meeting-reporter |
| Priority | select | `Urgent`, `High`, `Medium`, `Low` | Capital first letter. Mapped from confidence: 80-100 → High, 60-79 → Medium. Items <60 don't create standalone tasks. |
| Context | select | `Build`, `Research`, `Client`, `Comms`, `Quick Win` | Energy-aware scheduling label |
| Status | status | `Not started`, `In progress`, `On Hold`, `Completed`, `Abandoned` | |
| Client | relation | Relation to Clients data source | |
| Client Hub | relation | Relation to Client Hubs data source | |
| Project | relation | Relation to Projects data source | |
| Area | relation | Relation to Areas data source | Inherited from Project — only set if Project resolved and has Areas |
| Visible to Client | checkbox | Whether task appears in client portal | |

**Team member UUIDs (for Owner field)** are in `workspace.json` under `team_members[]`. Look up by name:

```
for member in workspace_config.team_members:
  if member.name matches extracted_owner_name:
    use member.notion_user_id
```

Example (after `/meeting-setup` populates):

| Person | Config path |
|--------|------|
| Jordan Chen (Founder) | `team_members[0].notion_user_id` |
| Alex Rivera (Co-founder) | `team_members[1].notion_user_id` |

### Creation Template

```
notion-create-pages with parent: { data_source_id: "{tasks_data_source_id_from_workspace_json}" }

Properties (SQLite format for Notion MCP):
  "Name":                  "<action_description>"
  "Owner":                 "[\"<user_uuid>\"]"           ← JSON array of user UUIDs
  "date:Due Date:start":   "<YYYY-MM-DD>"                ← extracted deadline, OR meeting_date + 7 days if none
  "date:Due Date:is_datetime": 0
  "Priority":              "<Urgent|High|Medium|Low>"
  "Status":                "Not started"
  "Area":                  "[\"<area_page_url>\"]"       ← from Project's Areas field, if resolved
```

**Notes:**
- Owner is `person` type — must use user UUIDs, not text names
- If no deadline extracted, default Due Date to meeting date + 7 calendar days. This ensures tasks appear in date-filtered dashboard views (This Week, Upcoming, etc.)
- Omit `Client`/`Client Hub`/`Project` relations if page_id not resolved
- Map owner names to UUIDs via the user ID table above
- If owner cannot be mapped to a UUID, omit Owner and flag for manual assignment
- **Do NOT set Do Date, My Day, or Context** from meeting-reporter — these are reserved for manual planning and future AI daily briefing system
- **Classification gate:** Only items classified as `new-task` by meeting-processor AND scoring 60+ create standalone tasks. Items classified as `existing-update`, `client-action`, `conversational`, or `strategic` skip task creation entirely — they route to the summary page, email, vault, or are omitted regardless of their confidence score

---

## Owner Resolution

The Owner field is `person` type — requires Notion user UUIDs, not text names.

| Extraction Pattern | Owner UUID | Notes |
|---|---|---|
| "Jordan" / Jordan Chen | `user-uuid-from-workspace-json` | |
| "Alex" / Alex Rivera | `user-uuid-2-from-workspace-json` | |
| "Partner" / partner name | Resolve to UUID via table above | |
| "Client: [name]" | Omit Owner | Flag for manual assignment — client actions don't map to team UUIDs |
| "Unassigned" / "Someone should..." | `["user-uuid-from-workspace-json", "user-uuid-2-from-workspace-json"]` | Assign to ALL team members so it appears on everyone's dashboard |
| Speaker self-reference ("I'll...") | Resolve speaker → UUID | Use participant list to identify speaker |

**When owner cannot be mapped to a UUID:**
- Assign to all team members so the task appears on everyone's dashboard. Someone can unassign themselves later.
- Use: `["user-uuid-from-workspace-json", "user-uuid-2-from-workspace-json"]`

**Client-owned actions** — When owner resolves to a client contact:
- Create task without Owner (client contacts don't have Notion UUIDs)
- Include in Email mode output under "Your Next Steps"

---

## Meeting-Type-Aware Routing Adjustments

| Meeting Type | Tasks | Summary | Special Handling |
|-------------|-------|---------|-----------------|
| `client` | All items, client actions flagged | Full summary + client-facing variant | Auto-suggest Email mode after routing |
| `prospect` | Focus on follow-ups, discovery actions | Full summary + prospect-facing variant | Auto-suggest Email mode after routing |
| `internal` | All items, no client actions | Full summary only (no client-facing) | Skip Email suggestion |
| `standup` | Blockers as high priority, updates as to-dos | Brief summary (exec only) | Compact output, skip discussion highlights |
| `strategy` | Decisions as high priority, research as to-dos | Full summary with decision emphasis | Auto-suggest Report mode for documentation |
| `hiring` | Follow-up tasks, candidate eval actions | Full summary + Candidate Evaluation section | Summary page under candidate's Topic page (Hiring Area) |
| `1on1` | Feedback items, development goals | Brief personal summary | Suggest Email only if requested |

---

## Summary Page Creation

After creating tasks, create a summary page under the client's Notion page.

### Steps

1. **Find client page** in Topics DB: `notion-search: { query: "<client_name>", data_source_url: "collection://{topics_data_source_id}" }` — pick the page with exact title match (first result). See "Workspace Structure" section above.
2. **Create child page**: Use `notion-create-pages` with parent = client page ID
3. **Set properties**: Meeting (relation), Client (relation), Date, Type, Status
4. **Add content blocks**: Follow `templates/notion-summary-template.md` block structure
5. **Add blocks sequentially**: Use `notion-append-block-children` for each section

### Fallback (No Client Page Found)

If the client page can't be located:
1. Create the summary page at the workspace root level (no parent page)
2. Flag in output: "Summary created at workspace root — client page '[Name]' not found"
3. User can move it manually in Notion

---

## Meeting Record Update

After routing is complete, update the source meeting's record in the Meetings DB:

```
notion-update-page: {
  page_id: "<meeting_page_id>",
  command: "update_properties",
  properties: {
    "Processed":              "__YES__",
    "Summary":                "<executive_summary_first_200_chars>...",
    "Tasks Created":          <count_of_tasks_created>,
    "Project":                "[\"<project_page_url>\"]"   ← link to related Project
  }
}
```

### Project Resolution

Meetings link directly to Projects via a dual relation. When routing:

1. **Resolve Project**: Search for the project related to this client/meeting:
   ```
   notion-search: { query: "<client_name> <project_keywords>" }
   ```
   Filter results to pages in the Projects data source (`collection://{projects_data_source_id}`).

2. **Set the relation**: Include the Project page URL in the meeting entry's `Project` field.
   This automatically populates the `Meetings` column on the Project page (dual relation).

3. **Fallback**: If no matching project is found:
   - Still create the meeting entry without the Project link
   - Flag in output: "Meeting created without Project link — no matching project found for [client]"
   - User can manually link in Notion later

**Result**: When viewing a Project in Notion, all related meetings appear in the `Meetings` relation column.

### Area Resolution (via Project)

When a Project is resolved for the meeting, check if that Project has an `Areas` relation:

1. **Fetch the Project page** (already fetched during Project Resolution)
2. **Check `Areas` property** — if it contains an area page URL, extract it
3. **Set on each task**: Include `"Area": "[\"<area_page_url>\"]"` in task creation properties

**Known Area Pages:**

**Area page IDs** are in `workspace.json` under `notion.areas_map`. Look up by area name. Common areas (users customise):

| Area | Config path |
|------|---------|
| (any) | `notion.areas_map.<area_name_lowercase>` |

**Fallback**: If no Project is resolved, or the Project has no Areas relation set — omit the Area property entirely. Do not fail or flag this; Area is optional enrichment.

If the meeting page_id is unknown, search by title + date. If not found, skip the update and flag it.

---

## Consultation Intelligence → Discovery Profile

When consultation intelligence items (Category 8) are present in the extraction, route them in two ways:

### A. Vault Storage (analytics)

Consultation items route to the Consultation Notes DB via meeting-vault Store mode — same as other vault categories. This enables cross-meeting queries ("What are Halo Foods's challenges?").

### B. Summary Page Discovery Profile

When consultation intelligence items (Category 8) are present, include a **"Discovery Profile"** section within the Summary Page — after Discussion Highlights, before the Source Meeting link. Each meeting gets a fresh summary page, so no dedup logic is needed.

**Block structure** (appended as part of the Summary Page block sequence in `templates/notion-summary-template.md`):

```
heading_2: "Discovery Profile"

heading_3: "Primary Challenges"
bulleted_list_item: "[challenge 1] — ⏱ Time"
bulleted_list_item: "[challenge 2] — 💰 Money"
bulleted_list_item: "[challenge 3] — ⚡ Energy"

heading_3: "Dream Outcome"
bulleted_list_item: "[outcome description]"

heading_3: "Current Efforts"
bulleted_list_item: "[what they're doing now]"

heading_3: "Bigger Picture / Vision"
bulleted_list_item: "[strategic context]"

heading_3: "Tech Stack"
bulleted_list_item: "[tool/platform]: [how it's used, by whom]"
```

**T.M.E. emoji mapping:**
- Time → ⏱
- Money → 💰
- Energy → ⚡

**Conditional inclusion:** Only add this section when Category 8 consultation intelligence items are present in the extraction. For hiring meetings, this section becomes "Candidate Evaluation" with adapted sub-categories (see hiring adaptation below).

### C. Optional Task Generation

- Dream Outcome items can generate strategic goal tasks in Tasks DB (Priority: Medium, tagged for review)
- Tech Stack items inform CTO Track handoff — when "looking to replace" or "outgrew" language is detected, flag for team lead

---

## Rate Limits

- **500ms between writes** — pause between each `notion-create-pages` or `notion-update-page` call
- **Backoff on 429**: 2s → 4s → 8s (exponential)
- **Max 3 retries** per call — after 3 failures, skip the item and continue
- **Log skipped items** — report them in the results table so user can retry manually
- **Batch awareness**: For meetings with 10+ action items, inform user: "Creating [N] tasks — this will take ~[N * 0.5]s"

---

## Graceful Degradation

### Relation Resolution Failures

If a Meeting or Client page_id cannot be resolved:
1. **Create the task anyway** — omit the relation property entirely
2. **Flag in output**: "Created without [Meeting/Client] link — page not found"
3. **Do not fail the entire routing operation** — partial results are valuable
4. Suggest: "You can manually link this in Notion later"

### Partial Failures

If some tasks fail to create:
1. Continue creating remaining tasks
2. Track failed items with error messages
3. Report failures in results table with reason
4. Offer: "Retry [N] failed items?"

### Missing Properties

If a property doesn't exist in the target database:
1. Skip that property in the creation call
2. Flag: "Property '[Name]' not found in Tasks DB — skipped"
3. Core properties (Title, Owner, Status) are required — fail the item if these can't be set
