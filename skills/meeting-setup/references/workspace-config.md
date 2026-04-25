# Workspace Config Reference

The Meeting Intelligence Pipeline never hardcodes Notion database IDs or team member UUIDs. Those are **workspace-specific** and get discovered at install time, then cached to a local config file the skills read on each invocation.

This is the seam between the public skill code and your private workspace.

---

## File location

```
~/.claude/meeting-intelligence/workspace.json
```

One file per user. Not per-project. The assumption is that a given user has one Notion workspace they route meetings into. If that ever changes, later versions can scope to project directories.

**Permissions:** `chmod 600` so only the owner can read it. Contains UUIDs that shouldn't be shared.

---

## Schema (v0.1.0)

```json
{
  "config_version": "0.1.0",
  "created_at": "2026-04-24T15:00:00Z",
  "updated_at": "2026-04-24T15:00:00Z",
  "notion": {
    "workspace_name": "My Workspace",
    "vault_parent_page_id": "page-uuid-for-meeting-intelligence-vault-parent",
    "databases": {
      "tasks": {
        "database_id": "db-uuid",
        "data_source_id": "collection://ds-uuid",
        "has_idempotency_key": true
      },
      "meetings": {
        "database_id": "db-uuid",
        "data_source_id": "collection://ds-uuid"
      },
      "topics": {
        "database_id": "db-uuid",
        "data_source_id": "collection://ds-uuid",
        "note": "Clients and candidates live here as Topic pages with Status property"
      },
      "projects": {
        "database_id": "db-uuid",
        "data_source_id": "collection://ds-uuid"
      },
      "areas": {
        "database_id": "db-uuid",
        "data_source_id": "collection://ds-uuid"
      },
      "insights": {
        "database_id": "db-uuid",
        "data_source_id": "collection://ds-uuid",
        "has_idempotency_key": true
      },
      "objections": {
        "database_id": "db-uuid",
        "data_source_id": "collection://ds-uuid",
        "has_idempotency_key": true
      },
      "client_stories": {
        "database_id": "db-uuid",
        "data_source_id": "collection://ds-uuid",
        "has_idempotency_key": true
      },
      "lessons_learned": {
        "database_id": "db-uuid",
        "data_source_id": "collection://ds-uuid",
        "has_idempotency_key": true
      },
      "patterns": {
        "database_id": "db-uuid",
        "data_source_id": "collection://ds-uuid"
      },
      "consultation_notes": {
        "database_id": "db-uuid",
        "data_source_id": "collection://ds-uuid",
        "has_idempotency_key": true
      },
      "contacts": {
        "database_id": "db-uuid",
        "data_source_id": "collection://ds-uuid"
      }
    },
    "areas_map": {
      "your_area_name": "page-uuid"
    },
    "clients_area_page_id": "page-uuid-for-clients-area-optional"
  },
  "team_members": [
    {
      "name": "Alex Rivera",
      "email": "alex@example.com",
      "notion_user_id": "user-uuid",
      "role": "Founder"
    },
    {
      "name": "Jordan Chen",
      "email": "jordan@example.com",
      "notion_user_id": "user-uuid",
      "role": "Co-founder"
    }
  ],
  "team_org_name": "Your Company",
  "unassigned_fallback_strategy": "all_team_members",
  "consultation_framework": {
    "name": "Default 5-category",
    "sub_categories": ["challenges", "dream-outcome", "current-efforts", "bigger-picture", "tech-stack"],
    "note": "Customise this list to match your discovery methodology. Sub-categories are used as select options in the Consultation Notes DB."
  }
}
```

---

## How skills consume it

Every skill in the pipeline reads this config at the top of each mode:

```
1. Check if ~/.claude/meeting-intelligence/workspace.json exists
2. If missing → inform user and suggest /meeting-setup
3. Parse config, validate config_version is "0.1.x"
4. Cache values in conversation context for the rest of this invocation
```

Skills that need specific values look them up:

| Need | Config path |
|------|------------|
| Tasks DB data source for writes | `notion.databases.tasks.data_source_id` |
| Team member UUID by name | `team_members[].notion_user_id` where `name` matches |
| Unassigned fallback | `team_members[*].notion_user_id` (all of them) |
| Vault parent page | `notion.vault_parent_page_id` |
| Consultation sub-categories | `consultation_framework.sub_categories` |

---

## How `/meeting-setup` populates it

On first run, the setup wizard:

1. Calls `notion-search` for each known database name (Tasks, Meetings, Topics, Projects, Areas, Insights, Objections, Client Stories, Lessons Learned, Patterns, Consultation Notes, Contacts)
2. For each found DB, captures both `database_id` (for search/fetch) and `data_source_id` (the `collection://` URL for create-pages)
3. Searches Notion users for the workspace and captures `notion_user_id` per team member. Asks the user to confirm names and emails.
4. Prompts for any missing data (e.g. org name, fallback strategy)
5. Writes `workspace.json` with `chmod 600`
6. Runs a smoke test: dry-run `/meeting-pipeline` to confirm all values resolve

On subsequent runs, `/meeting-setup` acts as a reconciler: shows what's in the config, what's changed in Notion, offers to update.

---

## Missing-property fallback

If a DB is missing the `Idempotency Key` property, the config records `has_idempotency_key: false` for that DB. Skills that try to write there get a clear warning: "Writes without idempotency protection. Retries may create duplicates. Run `/meeting-setup` to fix."

---

## Security note

`workspace.json` contains Notion UUIDs that identify specific databases and users in your workspace. While not a credential on its own (you still need Notion MCP auth to write), it's workspace-specific data. Treat it the same way you'd treat a `.env` file:

- Kept at `chmod 600`
- Never committed to git
- Not shared over public channels
- Regenerated by `/meeting-setup` if workspace changes
