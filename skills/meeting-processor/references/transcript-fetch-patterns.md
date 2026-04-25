# Transcript Fetch Patterns

How to retrieve meeting transcripts from supported sources. Try sources in priority order — stop at the first successful fetch.

## Priority Chain

```
1. Notion MCP (Notion AI meeting notes — summary + full transcript in one call)
2. Granola MCP (device-level, privacy-first, works offline)
3. Fellow MCP (API-based, pre-extracted action items)
4. User-provided text (paste or file path)
```

---

## Source 1: Notion MCP (Primary)

For meetings recorded with Notion's built-in AI meeting assistant. Notion AI auto-generates a structured summary and captures the full verbatim transcript. Both are returned in a single `notion-fetch` call.

### Available Tools

| Tool | Purpose | When to Use |
|------|---------|-------------|
| `notion-query-meeting-notes` | Find meetings with rich filters (date, title, attendee) | Primary discovery — "latest meeting", "today's meetings", "meeting with Halo Foods" |
| `notion-fetch` | Get full page content (summary + transcript) | Primary fetch — returns everything in one call |
| `notion-search` | Broad keyword search across all Notion | Fallback if query-meeting-notes doesn't find it |
| `notion-query-database-view` | Query Meetings DB with custom filters | "Unprocessed meetings" (filter: Processed = false) |

### Fetch Workflow

```
1. Discover meeting(s):
   - "Latest meeting" → notion-query-meeting-notes (no filters, returns most recent)
   - "Today's meetings" → notion-query-meeting-notes(filter_date: "today")
   - "Meeting with Halo Foods" → notion-query-meeting-notes(filter_title: "Halo Foods")
   - "Meeting with Jordan" → notion-query-meeting-notes(filter_attendee: "Jordan")
   - Fallback → notion-search(query: "[meeting name]")

2. Fetch content (for each meeting found):
   - notion-fetch(page_id: "[id from step 1]")
   - Returns: Notion AI summary + full verbatim transcript in one response
   - No separate transcript fetch step needed

3. Get supplementary metadata:
   - Attendees: available in query-meeting-notes results (no extra call needed)
   - Meeting date/time: in page properties from query results
   - Client name: infer from title, attendees, or meeting content
```

### Team User IDs (for attendee filtering)

Look up team member UUIDs from `~/.claude/meeting-intelligence/workspace.json` under `team_members[].notion_user_id`. Populated by `/meeting-setup` on first run.

### Notion AI Content Structure

Notion AI meeting notes have a consistent structure:

- **Summary section**: AI-generated summary with `[^url]` citation links back to transcript blocks
- **Action items**: Notion AI pre-extracts action items within the summary (similar to Fellow)
- **Full transcript**: Verbatim transcript appended below the summary
- **Citations**: `[^url]` references enable traceability from summary claims to source transcript

Important format notes:
- Transcript is **NOT diarized**. No speaker labels like "Speaker 1:" or "Jordan:". Speaker resolution relies on context clues, @mentions, and self-introductions.
- `include_transcript: true` parameter exists on `notion-fetch` — always pass it for safety, though output has been identical either way in testing.
- Rich text may contain @mentions — resolve these to participant names for speaker mapping.

### Notion AI Pre-Extraction Handling

Notion AI provides its own summary and action items. Handle them as seed data:

- **Summary**: Use as seed data for Pass 4 summary generation. Assign confidence 65 (Notion AI's extraction is decent but lacks our scoring and ORID framework). Our multi-pass extraction will produce richer output.
- **Action items**: Import as seed data for Pass 2 with `confidence: 60`. Re-score using our point-based system. Our extraction typically discovers items Notion AI missed (especially implicit commitments and conditional actions).
- **Citations**: Use `[^url]` links to trace extracted items back to source transcript blocks — improves confidence scoring accuracy.

### Batch Workflow

When user says "process today's meetings" or "process this week's meetings":

```
1. notion-query-meeting-notes(filter_date: "today")  — or "this_week"
2. For each meeting returned:
   a. notion-fetch(page_id: "[id]")
   b. Run full extraction pipeline (Steps 3-6)
   c. Present results per meeting
3. After all meetings processed:
   - Summary of total items extracted across all meetings
   - Ask about routing to vault/reporter
```

---

## Source 2: Granola MCP

Reads from local `cache-v3.json` — no API calls, works offline. Best for client-facing meetings (no visible bot, no audio stored).

### Available Tools (10)

| Tool | Purpose | When to Use |
|------|---------|-------------|
| `granola_get_recent_meetings` | List recent meetings | "Process my latest meeting" |
| `granola_list_meetings` | List meetings with filters | "Process my meeting from Tuesday" |
| `granola_search_meetings` | Full-text search | "Process the meeting about pricing" |
| `granola_get_meeting` | Get meeting metadata | After identifying meeting ID |
| `granola_get_transcript` | Get full transcript | Primary fetch — this is what you need |
| `granola_get_meeting_notes` | Get AI summary + user notes | Supplement to transcript |
| `granola_list_participants` | Get participant list | For speaker resolution in Pass 1 |
| `granola_get_statistics` | Meeting stats | Duration, talk time distribution |
| `granola_export_meeting` | Export in various formats | If structured export needed |
| `granola_analyze_patterns` | Cross-meeting analysis | For meeting-vault analytics |

### Fetch Workflow

```
1. Identify meeting:
   - "Latest" → granola_get_recent_meetings (limit: 1)
   - "Today's meeting with [name]" → granola_search_meetings(query: "[name]")
   - "Tuesday's standup" → granola_list_meetings(date: "2026-02-24")

2. Get transcript:
   - granola_get_transcript(meeting_id: "[id from step 1]")

3. Get supplementary data:
   - granola_list_participants(meeting_id: "[id]") → for speaker resolution
   - granola_get_meeting_notes(meeting_id: "[id]") → for user's own notes (merge with extraction)
```

### Data Format Notes

- Granola uses double-JSON encoding in cache-v3.json
- Speaker segments are labeled with "microphone" (local user) vs "system" (other participants) audio source
- AI summaries and human notes are stored separately — human notes are higher signal

---

## Source 3: Fellow MCP

API-based access to Fellow.ai meeting data. Pre-extracts some categories (action items, summaries) — use these as a starting point, not a replacement for multi-pass extraction.

### Available Tools

**API Tools:**

| Tool | Purpose | When to Use |
|------|---------|-------------|
| `fellow_search_meetings` | Search by keyword/date | Finding the right meeting |
| `fellow_get_meeting_transcript` | Get full transcript | Primary fetch |
| `fellow_get_meeting_summary` | Get Fellow's AI summary | Compare against our extraction |
| `fellow_get_action_items` | Get Fellow's extracted actions | Use as seed, re-score with our confidence system |
| `fellow_get_meeting_participants` | Get participant list | For speaker resolution |

**Database Tools (local cache):**

| Tool | Purpose | When to Use |
|------|---------|-------------|
| `fellow_sync_meetings` | Sync meetings to local DB | First-time setup or refresh |
| `fellow_get_all_action_items` | All action items across meetings | Cross-meeting analysis |
| `fellow_get_meetings_by_participants` | Filter by attendee | "All meetings with Client X" |
| `fellow_search_cached_notes` | Search local notes | Fast keyword search |
| `fellow_get_sync_status` | Check sync freshness | Before relying on cached data |

### Fetch Workflow

```
1. Identify meeting:
   - "Latest" → fellow_search_meetings(sort: "recent", limit: 1)
   - "Meeting with [name]" → fellow_get_meetings_by_participants(name: "[name]")

2. Get transcript:
   - fellow_get_meeting_transcript(meeting_id: "[id]")

3. Get supplementary data:
   - fellow_get_meeting_participants(meeting_id: "[id]")
   - fellow_get_action_items(meeting_id: "[id]") → seed data for Pass 2
   - fellow_get_meeting_summary(meeting_id: "[id]") → compare against our extraction
```

### Fellow Pre-Extraction Handling

Fellow provides its own action items and summaries. Handle them:
- **Action items**: Import as seed data for Pass 2 with `confidence: 60` (Fellow's extraction is decent but lacks our scoring system). Re-score using our point-based system. May discover items Fellow missed.
- **Summaries**: Compare against our Pass 4 summary. If Fellow's is significantly different, flag discrepancies for user review.

---

## Source 4: User-Provided Text

When no MCP source is available or user pastes/provides transcript directly.

### Handling

```
1. User pastes text → use directly as transcript
2. User provides file path → Read the file
3. User provides URL → attempt to fetch (if web-accessible)
```

### Format Detection

- **Diarized format** (Speaker N [timestamp]: text) — standard Whisper/Deepgram output. Parse speakers and timestamps.
- **Plain text** — No speaker labels. Flag that speaker resolution will be limited. Ask user for participant list.
- **Markdown** — Likely from a note-taking app. Parse headings as topic markers.
- **JSON** — Likely exported from an API. Look for `transcript`, `segments`, or `utterances` fields.

---

## Fallback Chain Logic

```
IF notion MCP installed:
  TRY notion-query-meeting-notes (with date/title/attendee filters as applicable)
  IF found → notion-fetch(page_id) → DONE
  ELSE TRY notion-search(query: meeting name)  — broader fallback
  IF found → notion-fetch(page_id) → DONE

IF granola MCP installed:
  TRY granola_get_recent_meetings or granola_search_meetings
  IF found → granola_get_transcript → DONE

IF fellow MCP installed:
  TRY fellow_search_meetings
  IF found → fellow_get_meeting_transcript → DONE

ASK user to provide transcript text or file path
```

## Speaker Resolution Across Sources

Regardless of source, resolve speakers using available context:

1. **Participant list** from MCP (Granola/Fellow provide explicit lists; Notion provides attendees in query-meeting-notes results) — highest accuracy
2. **@mentions** in Notion content — resolve to participant names
3. **Self-introductions** in transcript — "Hi, this is [name] from [company]"
4. **Name mentions** by other speakers — "What do you think, [name]?"
5. **Email domains** in attendees — external domain = client, internal = team
6. **Role inference** — "As the PM..." or "From the engineering side..."

### Notion-Specific Speaker Resolution

Notion AI transcripts are NOT diarized (no "Speaker 1:" labels). Additional resolution strategies:

- Check attendee list from `notion-query-meeting-notes` results — provides participant names
- Look for @mentions within the transcript content — Notion preserves these as rich text
- Use meeting title context (e.g., "Meeting with Halo Foods" → external attendees are likely Halo Foods employees)
- When speaker cannot be determined, attribute to the most likely speaker based on content context, or flag as `[Speaker - unresolved]`

Flag any speaker that couldn't be confidently resolved as `[Speaker N - unresolved]`.
