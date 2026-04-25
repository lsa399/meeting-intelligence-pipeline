---
name: meeting-setup
description: >
  First-run setup wizard for the Meeting Intelligence Pipeline. Provisions required
  Notion database properties (Idempotency Key on all vault DBs and Tasks DB), creates
  the Contacts DB if missing, configures the handoff directory, adds the handoff path
  to .gitignore, and runs a smoke test.

  Run once per workspace before using /meeting-pipeline. Safe to re-run — idempotent
  on all operations (skips properties that already exist).

  Use when: (1) first time using the pipeline in a workspace, (2) new Notion workspace
  needs provisioning, (3) a property was accidentally deleted, (4) user says "set up
  meeting pipeline", "provision DBs", "set up meeting intelligence".

  Do NOT use when: (a) just want to run a meeting — use /meeting-pipeline; (b) want
  to check if setup is correct — use /meeting-doctor instead.

  Trigger verbs (owned by this skill): setup, provision, configure, initialize,
  bootstrap, first-run, install-schema.
---

# Meeting Pipeline Setup Wizard

Idempotent first-run setup for the Meeting Intelligence Pipeline. Everything it does is safe to re-run.

## What this does

| Step | Action |
|------|--------|
| 1 | Check Notion MCP is connected |
| 2 | Discover or create the Meeting Intelligence Vault parent page |
| 3 | Discover vault DBs (Insights, Objections, Client Stories, Lessons, Patterns, Consultation Notes) |
| 4 | Create Contacts DB if missing |
| 5 | Add `Idempotency Key` rich_text property to Tasks DB + all 7 vault DBs |
| 6 | Discover team member Notion User IDs and confirm names with the user |
| 7 | Write `~/.claude/meeting-intelligence/workspace.json` with all discovered IDs |
| 8 | Ensure `.claude/handoff/meetings/` exists and is in `.gitignore` |
| 9 | Run a dry-run smoke test against `/meeting-pipeline` |

## Reference Files

| File | Read When | Content |
|------|-----------|---------|
| `references/workspace-config.md` | Step 7 (writing config) | Full schema for workspace.json (v0.1.0), security notes, consumer pattern |

## Workflow

### Step 1: Verify Notion MCP

```
notion-search: { query: "test" }
```

If this fails: "Notion MCP not authenticated. Run `claude mcp add --transport http --scope user notion https://mcp.notion.com/mcp` first, then re-run `/meeting-setup`."

### Step 2: Find / create the vault parent page

1. Search Notion for "Meeting Intelligence Vault"
2. If found → cache the page ID
3. If not found → ask user: "No Meeting Intelligence Vault page found. Create one under [workspace root / a chosen parent]?"
4. On confirmation, create the parent page

### Step 3: Discover vault databases

For each expected DB (Insights, Objections, Client Stories, Lessons Learned, Patterns, Consultation Notes, Contacts):

1. Search by name
2. If found → cache ID, continue
3. If missing → flag for creation in Step 4

Report findings:

```
Vault Database Discovery:
  ✓ Insights ({id})
  ✓ Objections ({id})
  ✗ Contacts (missing — will create)
  ...
```

### Step 4: Create missing databases

For any missing DB, use the schema from `skills/meeting-vault/references/notion-vault-schema.md`. Create under the vault parent page.

**Special case: Contacts DB** — full schema in vault's reference doc. Required properties: Name (title), Email, Company, Client, Role, Is Internal, Meeting Count, First Seen, Last Seen, Meetings, Notion User ID, Notes, Tags, Status.

### Step 5: Add Idempotency Key property

For each of these databases, check if an `Idempotency Key` rich_text property exists. If not, add it:

- Tasks DB
- Insights DB
- Objections DB
- Client Stories DB
- Lessons Learned DB
- Patterns DB
- Consultation Notes DB
- Contacts DB

The Notion MCP does not always expose schema-modification calls — if direct addition isn't possible, output exact instructions for the user:

> "Please add a rich_text property named `Idempotency Key` to the following databases in Notion:
>   - Tasks
>   - Insights
>   - [etc.]
>
> Once done, re-run `/meeting-setup --verify` to confirm."

### Step 6: Discover team members

1. Use Notion MCP to list workspace users (or ask the user for names + emails)
2. For each team member, capture: name, email, notion_user_id, role
3. Confirm with the user before writing

### Step 7: Write workspace.json

Read `references/workspace-config.md` for the schema (v0.1.0).

Write atomic (tmp-then-rename) to `~/.claude/meeting-intelligence/workspace.json`:

```bash
mkdir -p ~/.claude/meeting-intelligence
tmp=$(mktemp)
# ... write JSON content to $tmp ...
mv "$tmp" ~/.claude/meeting-intelligence/workspace.json
chmod 600 ~/.claude/meeting-intelligence/workspace.json
```

The JSON must include:
- `config_version: "0.1.0"`
- `created_at` and `updated_at` (ISO 8601)
- `notion.workspace_name`, `notion.vault_parent_page_id`
- `notion.databases.<name>` entries for all 12 expected DBs (tasks, meetings, topics, projects, areas, insights, objections, client_stories, lessons_learned, patterns, consultation_notes, contacts), each with `database_id`, `data_source_id`, and `has_idempotency_key`
- `notion.areas_map` (any area name → page_id mapping)
- `team_members[]` with name, email, notion_user_id, role
- `team_org_name`
- `consultation_framework.sub_categories` (default: challenges, dream-outcome, current-efforts, bigger-picture, tech-stack)

### Step 8: Prepare handoff directory

```bash
mkdir -p .claude/handoff/meetings

# Check .gitignore
if ! grep -q "^.claude/handoff/meetings/" .gitignore 2>/dev/null; then
  echo ".claude/handoff/meetings/" >> .gitignore
  echo "Added .claude/handoff/meetings/ to .gitignore"
fi
```

### Step 9: Smoke test

Run `/meeting-pipeline --dry-run` against a fake meeting reference to verify:
- All five pipeline skills are installed
- Handoff directory writable
- Notion DBs discoverable with cached IDs
- No version mismatches

Report:

```
## Setup Complete

| Component | Status |
|-----------|--------|
| Notion MCP | ✓ Connected |
| Vault parent page | ✓ {Name} ({id}) |
| Vault databases | ✓ 7/7 ready |
| Tasks DB | ✓ Idempotency Key present |
| Handoff directory | ✓ `.claude/handoff/meetings/` |
| `.gitignore` | ✓ Entry added |
| Pipeline skills | ✓ 5/5 installed |

Ready to process meetings. Start with `/meeting-pipeline "your first meeting"`.
```

If any step fails, report what's blocking and how to fix.

## Re-run Safety

Every step is idempotent:
- Existing DBs are kept, not recreated
- Existing Idempotency Key properties are kept
- `.gitignore` entry is only added if missing
- Handoff directory creation uses `-p` flag (no error if exists)

Run `/meeting-setup` any time you suspect drift or after a Notion workspace reorganization.
