# Meeting Intelligence Handoff Contract (v0.1.0)

A **documented interchange format** between the four Meeting Intelligence skills — not a public standard. Treat as a versioned internal contract: minor versions add fields, major versions require migration. Ship with `schema_version: "0.1.0"` until the ontology has stabilised across 20+ real meetings.

This is the **spine** of the pipeline — every skill reads or writes a JSON file matching this schema.

---

## File Location

**Canonical path:** `{cwd}/.claude/handoff/meetings/`

| File | Written By | Read By | Purpose |
|------|-----------|---------|---------|
| `{YYYY-MM-DD}_{slug}.json` | meeting-processor | meeting-vault, meeting-reporter, meeting-pipeline | Per-meeting extraction — full record, replayable |
| `_latest.json` | meeting-processor | meeting-vault, meeting-reporter, meeting-pipeline | Pointer to most recent extraction — default lookup |
| `{YYYY-MM-DD}_{slug}.routed.json` | meeting-reporter | meeting-pipeline | Post-routing state (task IDs, summary page URL, status) |
| `{YYYY-MM-DD}_{slug}.vaulted.json` | meeting-vault | meeting-pipeline | Post-vault state (DB page IDs, contact IDs, patterns updated) |

**Slug format:** lowercased, spaces→dashes, non-alphanumeric stripped, max 40 chars.
Example: `"Halo Foods Q1 QBR"` → `halo-foods-q1-qbr` → `2026-04-22_halo-foods-q1-qbr.json`

**Create the directory if it doesn't exist.** Skills must handle the first-run case:
```bash
mkdir -p .claude/handoff/meetings
```

---

## Schema — Meeting Extraction (v0.1.0)

```json
{
  "contract_version": "0.1.0",
  "generated_at": "2026-04-24T14:32:18Z",
  "generator": {
    "skill": "meeting-processor",
    "version": "0.1.0"
  },
  "pipeline_state": {
    "extracted": true,
    "vaulted": false,
    "routed": false,
    "emailed": false,
    "reported": false
  },
  "meeting": {
    "title": "Halo Foods Q1 QBR",
    "slug": "halo-foods-q1-qbr",
    "date": "2026-04-22",
    "duration_minutes": 58,
    "type": "client",
    "client_name": "Halo Foods",
    "source": {
      "tool": "notion-ai",
      "transcript_ref": "page_id_or_file_path",
      "transcript_url": "https://notion.so/..."
    }
  },
  "participants": [
    {
      "name": "Paula Bryant",
      "email": "paula@halofoods.com",
      "role": "VP Operations",
      "company": "Halo Foods",
      "is_internal": false,
      "notion_user_id": null,
      "spoke_count": 14,
      "first_seen_in_pipeline": "2026-04-22"
    },
    {
      "name": "Alex Rivera",
      "email": "alex@example.com",
      "role": "Co-founder",
      "company": "Your Company",
      "is_internal": true,
      "notion_user_id": "user-uuid-alex-from-workspace-json",
      "spoke_count": 22,
      "first_seen_in_pipeline": "2025-11-02"
    }
  ],
  "extraction": {
    "mode": "deep",
    "passes_completed": 5,
    "meeting_type_confidence": 95
  },
  "summaries": {
    "executive": "3-5 sentence summary for someone who wasn't there",
    "detailed_by_topic": [
      { "topic": "Topic 1", "summary": "..." }
    ],
    "client_facing": "Professional tone — commitments and next steps only"
  },
  "action_items": [
    {
      "id": "ai-001",
      "idempotency_key": "halo-foods-q1-qbr_2026-04-22_action_001",
      "action": "Send the pricing proposal",
      "owner": "Jordan",
      "owner_uuid": "user-uuid-jordan-from-workspace-json",
      "classification": "new-task",
      "priority": "High",
      "deadline": "2026-04-29",
      "confidence": 85,
      "source_speaker": "Jordan",
      "source_excerpt": "I'll send the pricing proposal by Friday",
      "routing": {
        "destination": "notion-tasks",
        "auto_create": true
      }
    }
  ],
  "todos": [
    {
      "id": "td-001",
      "todo": "Book the next check-in",
      "suggested_owner": "Alex",
      "category": "admin",
      "confidence": 60
    }
  ],
  "insights": [
    {
      "id": "ins-001",
      "insight": "Clear actionable statement",
      "category": "market",
      "why_it_matters": "1-2 sentences",
      "confidence": 80,
      "source_speaker": "Paula",
      "source_excerpt": "...",
      "tags": ["keyword1", "keyword2"]
    }
  ],
  "objections": [
    {
      "id": "obj-001",
      "objection": "Concern statement",
      "raised_by": "Paula Bryant",
      "severity": "significant",
      "status": "unresolved",
      "resolution": "Unresolved",
      "context": "What prompted it",
      "confidence": 75,
      "source_excerpt": "..."
    }
  ],
  "client_stories": [
    {
      "id": "cs-001",
      "title": "Story title",
      "story_type": "success",
      "client": "Halo Foods",
      "situation": "Starting state",
      "complication": "What changed",
      "resolution": "Outcome",
      "metrics": "30% cost reduction",
      "usable_in": ["proposal", "case-study"],
      "key_quote": "...",
      "confidence": 80
    }
  ],
  "lessons_learned": [
    {
      "id": "ll-001",
      "lesson": "Clear statement",
      "why_it_matters": "Impact and significance",
      "transferable_to": ["similar_context_1"],
      "tags": ["keyword1"],
      "confidence": 75,
      "source_excerpt": "..."
    }
  ],
  "consultation_intelligence": {
    "primary_challenges": [
      { "id": "cc-001", "challenge": "...", "tme": "Time", "confidence": 85, "source_excerpt": "..." }
    ],
    "dream_outcome": [
      { "id": "cd-001", "outcome": "...", "confidence": 80, "source_excerpt": "..." }
    ],
    "current_efforts": [
      { "id": "ce-001", "effort": "...", "working": true, "confidence": 75, "source_excerpt": "..." }
    ],
    "bigger_picture": [
      { "id": "cb-001", "context": "...", "confidence": 70, "source_excerpt": "..." }
    ],
    "tech_stack": [
      { "id": "ct-001", "tool": "...", "used_by": "leadership", "used_for": "...", "confidence": 90, "source_excerpt": "..." }
    ]
  },
  "routing_summary": {
    "notion_tasks": { "auto_create": 3, "review_flagged": 1, "summary_possible": 2 },
    "vault_insights": 4,
    "vault_objections": 2,
    "vault_stories": 1,
    "vault_lessons": 3,
    "vault_consultation": 8,
    "vault_contacts_upsert": 3,
    "email_suggested": true,
    "report_suggested": false
  }
}
```

---

## Schema — Vaulted State (v1.0)

Written by meeting-vault Store mode after pages are created in Notion. This is an **append** to the extraction file (written as a sibling `.vaulted.json`):

```json
{
  "contract_version": "1.0",
  "vaulted_at": "2026-04-24T14:45:00Z",
  "meeting_ref": "2026-04-22_halo-foods-q1-qbr.json",
  "notion_pages": {
    "insights": [
      { "extraction_id": "ins-001", "notion_page_id": "abc-123", "notion_url": "https://notion.so/..." }
    ],
    "objections": [...],
    "client_stories": [...],
    "lessons_learned": [...],
    "consultation_notes": [...]
  },
  "contacts_upserted": [
    { "name": "Paula Bryant", "notion_page_id": "def-456", "action": "created", "meeting_count": 1 },
    { "name": "Jordan Chen", "notion_page_id": "ghi-789", "action": "updated", "meeting_count": 17 }
  ],
  "patterns": {
    "updated": [
      { "pattern_title": "Slow onboarding friction", "new_count": 4 }
    ],
    "newly_detected": []
  },
  "errors": [],
  "rate_limit_retries": 0
}
```

---

## Schema — Routed State (v1.0)

Written by meeting-reporter Route mode after Notion writes. Sibling `.routed.json`:

```json
{
  "contract_version": "1.0",
  "routed_at": "2026-04-24T14:50:00Z",
  "meeting_ref": "2026-04-22_halo-foods-q1-qbr.json",
  "tasks_created": [
    { "extraction_id": "ai-001", "notion_page_id": "...", "notion_url": "...", "owner_set": true }
  ],
  "summary_page": {
    "notion_page_id": "...",
    "notion_url": "...",
    "parent_client_page_id": "..."
  },
  "meeting_record_updated": true,
  "project_link_set": true,
  "emails_drafted": [],
  "reports_generated": [],
  "errors": []
}
```

---

## Idempotency Keys

Every extractable item (action_items, todos, insights, objections, client_stories, lessons_learned, consultation_intelligence.*) carries an `idempotency_key` field. Format:

```
{meeting_slug}_{meeting_date}_{category}_{zero_padded_index}
```

Example: `halo-foods-q1-qbr_2026-04-22_action_001`

**Why this matters:**
- Route mode fails partway through task creation → user retries → without idempotency keys, you get duplicate Notion tasks
- Storage mode fails on 5th of 12 insights → retry writes 12, now you have 17 insights, 5 duplicated

**How consumers use it:**
- Before creating a Notion page for an item, query the destination DB for `idempotency_key` field match
- If found → skip creation, log "already routed"
- If not found → create page, store `idempotency_key` in a dedicated property (add to each vault DB schema)

Each vault DB and the Tasks DB need an `Idempotency Key` rich_text property for this to work. First-run setup wizard (`/meeting-setup`) provisions this.

---

## Contract Rules

### Required Fields

Skills consuming a handoff JSON must validate these fields exist:

- `contract_version` — **fail loud** if major version mismatch (current: 0.x, pre-1.0 rules apply)
- `meeting.title`, `meeting.date`, `meeting.type`
- `participants` (may be empty array if unknown)
- `pipeline_state` — used to decide next stage

### Versioning

- **Pre-1.0 (0.x)**: expect breaking changes. Consumers must check exact version and refuse unknown 0.x versions. No forward compatibility promised.
- **Minor version bumps** (1.0 → 1.1): additive only — new optional fields. Consumers ignore unknown fields.
- **Major version bumps** (1.0 → 2.0): breaking changes — require migration logic.
- Skills reject handoff files with higher major version than they support with a clear error: "Handoff was produced by meeting-processor v{X} but this vault expects v{Y}. Upgrade with `/meeting-upgrade` or re-process."

### Sibling Compatibility Check

Each skill on invocation checks for sibling skills it expects:

```bash
# meeting-vault Store mode checks that meeting-processor version is compatible
if ! compatible_version($handoff.generator.version); then
  echo "ERROR: handoff produced by meeting-processor v${v} incompatible with this vault (expects 0.1.x)"
  exit 1
fi
```

This prevents partial-install states where a user has updated one skill but not the others.

### Unknown Fields

Consumers **must** preserve unknown fields when writing back. This lets new skills add fields without breaking older skills.

### Atomicity

Writes to `_latest.json` must be atomic — write to temp file, then rename. This prevents partial reads if another skill reads mid-write:

```bash
tmp=$(mktemp)
echo "$json" > "$tmp"
mv "$tmp" .claude/handoff/meetings/_latest.json
```

### Discovery

When a consuming skill starts:

1. Check CLI argument for explicit path (`--handoff /path/to/file.json`)
2. Check most recent conversational mention of a meeting
3. Default to `.claude/handoff/meetings/_latest.json`
4. If none found, prompt user to provide extraction or invoke meeting-processor first

---

## Privacy Note

Handoff JSON files contain full transcripts quoted as `source_excerpt`. These are **local-only artifacts** — not synced to git by default. The pipeline adds this to `.gitignore`:

```
.claude/handoff/meetings/
```

Users who want to share extractions (team sync, cross-device) should do so intentionally — not via git commits.

---

## Schema Evolution Log

| Version | Date | Change |
|---------|------|--------|
| 0.1.0 | 2026-04-24 | Initial contract — 8 extraction categories, participants with contact fields, pipeline_state tracking, vaulted/routed sibling files, idempotency keys on all items |
