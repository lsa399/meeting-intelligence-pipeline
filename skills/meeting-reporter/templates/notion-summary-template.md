# Notion Summary Page Template

Page structure for the child summary page created under a client's Notion page. Used by Route mode when creating meeting summary pages.

---

## Page Title Format

```
Meeting Summary: [Meeting Title] — [YYYY-MM-DD]
```

## Page Properties

| Property | Type | Value |
|----------|------|-------|
| Meeting | relation | Link to source meeting page in Meetings DB |
| Client | relation | Link to client page in Clients DB |
| Date | date | Meeting date (ISO 8601) |
| Type | select | Meeting type: `client`, `prospect`, `consultation`, `hiring`, `internal`, `standup`, `strategy`, `1on1` |
| Status | select | `complete` |

---

## Block Structure

Create page children in this order using `notion-append-block-children`:

### 1. Executive Summary (heading_2 + paragraph)

```json
{ "type": "heading_2", "heading_2": { "rich_text": [{ "text": { "content": "Executive Summary" } }] } }
```

Followed by 1 paragraph block with 3-5 sentences. Max 2000 chars — if longer, split at sentence boundaries into multiple paragraph blocks.

### 2. Key Decisions (heading_2 + bulleted_list_item[])

One bulleted list item per decision. Format: **Decision** — rationale (if available).

### 3. Action Items (heading_2 + table)

Table with columns: Owner | Action | Deadline | Priority | Status

```json
{
  "type": "table",
  "table": {
    "table_width": 5,
    "has_column_header": true,
    "children": [
      { "type": "table_row", "table_row": { "cells": [
        [{ "text": { "content": "Owner" } }],
        [{ "text": { "content": "Action" } }],
        [{ "text": { "content": "Deadline" } }],
        [{ "text": { "content": "Priority" } }],
        [{ "text": { "content": "Status" } }]
      ] } }
    ]
  }
}
```

One table_row per action item + to-do. Sort by priority (H > M > L), then by owner.

### 3b. Progress & Notes (heading_2 + heading_3[] + bulleted_list_item[])

This section absorbs items that previously became orphan tasks. It captures context within the summary page, fitting the workflow of reading summaries then structuring work manually.

```json
{ "type": "heading_2", "heading_2": { "rich_text": [{ "text": { "content": "Progress & Notes" } }] } }
```

Three sub-sections:

**Progress Updates** (items classified `existing-update`):

```json
{ "type": "heading_3", "heading_3": { "rich_text": [{ "text": { "content": "Progress Updates" } }] } }
```
One bulleted_list_item per update. Format: **[Deliverable/workstream]** — [status from meeting]

**Client Commitments** (items classified `client-action`):

```json
{ "type": "heading_3", "heading_3": { "rich_text": [{ "text": { "content": "Client Commitments" } }] } }
```
One bulleted_list_item per client action. Format: **[Client name]** will [action] by [date if mentioned]

**Possible Tasks** (items scoring 40-59, for human promotion):

```json
{ "type": "heading_3", "heading_3": { "rich_text": [{ "text": { "content": "Possible Tasks" } }] } }
```
One bulleted_list_item per possible task. Format: [action description] — Owner: [name], Score: [n]/100. Include enough context for the user to decide whether to promote to a standalone task.

**Conditional inclusion:** Only add this section when `existing-update`, `client-action`, or confidence 40-59 items are present. Omit the section entirely if all items were either created as tasks or discarded.

### 4. Next Steps (heading_2 + numbered_list_item[])

Top 3-5 next steps distilled from action items and discussion. Forward-looking language.

### 5. Discussion Highlights (heading_2 + toggle[])

One toggle block per discussion topic from the detailed summary. Toggle title = topic name; toggle children = summary paragraph(s).

```json
{
  "type": "toggle",
  "toggle": {
    "rich_text": [{ "text": { "content": "[Topic Name]" } }],
    "children": [
      { "type": "paragraph", "paragraph": { "rich_text": [{ "text": { "content": "[Topic summary]" } }] } }
    ]
  }
}
```

### 5b. Discovery Profile (heading_2 + heading_3[] + bulleted_list_item[]) — CONDITIONAL

**Only include when Category 8 consultation intelligence items are present in the extraction.** For hiring meetings, this section becomes "Candidate Evaluation" with adapted sub-categories.

```json
{ "type": "heading_2", "heading_2": { "rich_text": [{ "text": { "content": "Discovery Profile" } }] } }
```

Sub-sections (each heading_3 + bulleted_list_item[]):

```json
{ "type": "heading_3", "heading_3": { "rich_text": [{ "text": { "content": "Primary Challenges" } }] } }
```
One bulleted_list_item per challenge. Format: `[challenge description] — ⏱ Time` / `💰 Money` / `⚡ Energy` (T.M.E. classification).

```json
{ "type": "heading_3", "heading_3": { "rich_text": [{ "text": { "content": "Dream Outcome" } }] } }
```
One bulleted_list_item per outcome.

```json
{ "type": "heading_3", "heading_3": { "rich_text": [{ "text": { "content": "Current Efforts" } }] } }
```
One bulleted_list_item per effort (include what's working and what's not).

```json
{ "type": "heading_3", "heading_3": { "rich_text": [{ "text": { "content": "Bigger Picture / Vision" } }] } }
```
One bulleted_list_item per strategic context item.

```json
{ "type": "heading_3", "heading_3": { "rich_text": [{ "text": { "content": "Tech Stack" } }] } }
```
One bulleted_list_item per tool/platform. Format: `[tool]: [how it's used, by whom]`

**Hiring meeting adaptation:** When meeting type is `hiring`, use these adapted headings:
- "Primary Challenges" → "Gaps / Concerns"
- "Dream Outcome" → "Ideal Profile"
- "Current Efforts" → "Background"
- "Bigger Picture / Vision" → "Goals / Motivation"
- "Tech Stack" → "Tech Stack" (unchanged)

For agency interviews, add additional sub-sections: "Pricing Model", "Team Allocation", "Communication Process", "QA Process", "IP/NDA Terms", "Contract Terms", "References".

### 6. Source Meeting Link (heading_2 + paragraph)

Link back to the original meeting page:

```
Source: [Meeting Title — YYYY-MM-DD](notion-page-url)
Processed: [YYYY-MM-DD] by meeting-reporter
```

---

## Rich Text Constraints

- **2000 characters per block** — Notion API limit for rich_text content
- Split long content at sentence boundaries (never mid-word)
- For action item descriptions exceeding cell limits, truncate to 200 chars + "..."
- Toggle children: split paragraphs at 2000 chars into multiple paragraph blocks
