# Query Patterns

Notion MCP query patterns, rate limit handling, and 6 standard query types for the meeting vault.

---

## Tool Reference

### When to Use Each Tool

| Tool | Purpose | When |
|------|---------|------|
| `notion-search` | Full-text search across all accessible pages/databases | Finding pages by keyword, discovering database IDs, fuzzy matching |
| `notion-query-database-view` | Structured query with filters and sorts on a specific database | Filtered queries (by status, date range, client), sorted results |
| `notion-get-page` | Retrieve a single page with all properties | When you have a page ID and need full details |
| `notion-retrieve-block-children` | Get page content blocks | When you need the body content of a page (not just properties) |

### Tool Signatures

**notion-search:**
```json
{
  "query": "<search_text>"
}
```
Returns up to 100 results per call. Use cursor for pagination.

**Important:** `notion-search` does NOT support the `filter` parameter. To distinguish pages from databases, check the `type` field in each returned result manually.

**notion-query-database-view:**
```json
{
  "database_id": "<db_id>",
  "view_id": "<view_id>",
  "filter": { ... },
  "sorts": [{ "property": "<name>", "direction": "descending" }],
  "page_size": 100
}
```
Note: `view_id` is optional. Omit it to query the default view.

---

## Rate Limit Handling

Notion API enforces **3 requests per second** average per integration.

### Standard Delays

| Operation | Delay |
|-----------|-------|
| Between sequential reads | 350ms (safe margin under 3/sec) |
| Between sequential writes | 500ms (writes are heavier) |
| After batch of 5+ operations | 1000ms pause |
| After receiving 429 (rate limited) | Respect `Retry-After` header, minimum 2000ms |

### Backoff Strategy

```
Attempt 1: Wait 2 seconds
Attempt 2: Wait 4 seconds
Attempt 3: Wait 8 seconds
Max retries: 3 (then report failure to user)
```

### Pagination

Notion returns max 100 results per query. For larger result sets:

1. Make initial query (no `start_cursor`)
2. Check response for `has_more: true` and `next_cursor`
3. If more results needed, query again with `start_cursor: <next_cursor>`
4. Add 350ms delay between pagination requests
5. Collect and merge all pages of results before processing

---

## 6 Standard Query Patterns

### Query 1: Brief Me on Client X

**Intent signals:** "brief me on", "what do we know about", "client overview", "prep me for [client]"

**Execution:**
1. Query each vault DB with the client name as text filter (Client is a `text` field, not a relation):
   - Insights: `notion-search: { query: "<client_name>" }` — filter results to Insights DB pages
   - Objections: `notion-search: { query: "<client_name>" }` — filter results to Objections DB pages
   - Client Stories: `notion-search: { query: "<client_name>" }` — filter results to Client Stories DB pages
   - Or use `notion-query-database-view` with a text filter on the Client property for more precise results
2. Query Meetings DB for recent meetings with this client
3. Query Lessons Learned (filter by tags matching client name)

**Result format:**
```
## Client Brief: [Client Name]

### Recent Meetings ([count])
- [Date]: [Meeting title] — [executive summary snippet]

### Key Insights ([count])
- [Category]: [Insight] (confidence: [H/M/L])

### Open Objections ([count unresolved])
- [Objection] — [severity] — raised [date]

### Client Stories ([count])
- [Story title] — [type] — usable in: [contexts]

### Relevant Lessons ([count])
- [Lesson] — transferable to: [contexts]
```

### Query 2: Unresolved Objections

**Intent signals:** "unresolved objections", "open concerns", "what's blocking", "outstanding issues"

**Execution:**
1. Query Objections DB:
   - Filter: Status = `unresolved` OR Status = `deferred`
   - Sort: Severity (blocking first), then date (newest first)
2. Group results by Severity
3. For each objection, read Meeting and Client text fields for context

**Result format:**
```
## Unresolved Objections ([count])

### Blocking ([count])
| Objection | Client | Raised | Meeting | Date |
|-----------|--------|--------|---------|------|

### Significant ([count])
| Objection | Client | Raised | Meeting | Date |
|-----------|--------|--------|---------|------|

### Deferred ([count])
| Objection | Client | Status | Deferred Since |
|-----------|--------|--------|---------------|
```

### Query 3: Stories About [Topic]

**Intent signals:** "stories about", "case studies for", "examples of", "find stories", "client stories about"

**Execution:**
1. `notion-search: { query: "<topic>" }` — check `type` field in results, keep only pages from Client Stories DB
2. If few results, also query Client Stories DB by Tags multi_select matching topic keywords
3. Sort by Confidence (high first), then Story Type

**Result format:**
```
## Client Stories: [Topic] ([count] found)

### [Story Title]
**Client:** [name] | **Type:** [type] | **Confidence:** [H/M/L]
**Situation:** [summary]
**Complication:** [summary]
**Resolution:** [summary]
**Usable in:** [contexts]
**Key quote:** "[quote]"
---
[Repeat for each story]
```

### Query 4: Active Patterns

**Intent signals:** "patterns", "what's emerging", "trends", "recurring themes", "what keeps coming up"

**Execution:**
1. Query Patterns DB:
   - Filter: Status = `active` OR Status = `monitoring`
   - Sort: Occurrence Count (descending), then Last Updated (newest first)
2. For each pattern, resolve Related Meetings for context

**Result format:**
```
## Active Patterns ([count])

| Pattern | Type | Occurrences | Confidence | Last Seen | Status |
|---------|------|-------------|------------|-----------|--------|

### Pattern Details

#### [Pattern Title]
- **Type:** [type]
- **Occurrences:** [count] across [N] meetings
- **Notes:** [analysis notes]
- **Related meetings:** [list]
```

### Query 5: Weekly Digest

**Intent signals:** "this week", "weekly review", "what happened this week", "weekly digest", "week summary"

**Execution:**
1. Calculate date range: Monday to today (or last 7 days)
2. Query Meetings DB: filter by Date in range
3. For each meeting found, query vault DBs for items with matching Meeting text field
4. Query Patterns DB: filter by Last Updated in range
5. Aggregate counts by category

**Result format:**
```
## Weekly Digest: [Date Range]

### Meetings Processed ([count])
- [Date]: [Title] with [Client] — [action items count] actions, [insights count] insights

### New Vault Entries This Week
| Category | Count | Highlights |
|----------|-------|-----------|
| Insights | [n] | [top 2 by confidence] |
| Objections | [n] | [blocking count] blocking |
| Client Stories | [n] | [high-quality count] ready to use |
| Lessons | [n] | [top by transferability] |

### Pattern Updates
- [New patterns detected this week]
- [Patterns with increased occurrence count]

### Action Required
- [Unresolved blocking objections]
- [Low-confidence items needing review]
```

### Query 6: Insights About [Topic]

**Intent signals:** "insights about", "what do we know about", "intelligence on", "findings about"

**Execution:**
1. `notion-search: { query: "<topic>" }` — check `type` field in results, keep only pages from Insights DB
2. Also query Insights DB by Tags multi_select and Category select matching topic
3. Sort by Confidence (high first), then date (newest first)
4. Limit to top 10 results, note total count

**Result format:**
```
## Insights: [Topic] ([count] found, showing top 10)

### [Category]: [Insight Title]
**Confidence:** [H/M/L] | **Meeting:** [title, date] | **Client:** [name]
**Why it matters:** [explanation]
**Source:** "[quote]" — [speaker]
**Tags:** [tag1, tag2]
---
[Repeat for each insight]
```

---

## Result Formatting Rules

### Metadata Header

Every query response starts with:
```
**Query:** [what was asked]
**Databases searched:** [list]
**Results:** [count] items found
**Date range:** [if applicable]
```

### Pagination UX

- Show top 10 results by default
- If more exist: "Showing 10 of [N] results. Say 'show more' for the next page."
- Track cursor position for follow-up requests

### Zero Results Guidance

If no results found:
1. Confirm the search was executed correctly (show which DBs were queried)
2. Suggest alternative queries: "Try searching for [related terms]"
3. Check if vault has any data: "Your [DB name] database has [N] total entries"
4. If DB is empty: "No data in [DB] yet. Process some meetings first with meeting-processor, then store results here."
