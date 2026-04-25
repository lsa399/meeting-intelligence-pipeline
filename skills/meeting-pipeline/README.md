# Meeting Intelligence Pipeline

A seven-skill bundle for Claude Code that turns meeting transcripts into structured knowledge in your Notion workspace.

```
/meeting-intelligence (prep)
        ↓
/meeting-processor (extract)
        ↓
/meeting-vault (store + query + analyze)
        ↓
/meeting-reporter (route + email + report)
```

Or run the full flow in one shot with checkpoints:

```
/meeting-pipeline
```

---

## What this does

Give it a transcript. You get back:

1. **Structured extraction**: 8 categories (action items, to-dos, insights, objections, client stories, lessons, consultation intel, summaries) with 0-100 confidence scores
2. **Notion Tasks**: high-confidence action items auto-created, assigned to the right owner
3. **Notion Summary Page**: under the client's page, with meeting recap and Discovery Profile
4. **Vault storage**: cross-meeting analytics in 7 databases (insights, objections, stories, lessons, patterns, consultation notes, contacts)
5. **Contact history**: every attendee persisted across meetings, so "who have we met at Halo Foods?" becomes a query
6. **Draft client recap email**: with vault-sourced continuity (what we promised last time, open objections)
7. **Optional PDF or PPTX**: professional meeting reports via file-factory

---

## Installation

### Prerequisites

- Claude Code installed
- Notion MCP authenticated: `claude mcp add --transport http --scope user notion https://mcp.notion.com/mcp`
- (Optional) the file-factory skill if you want PDF or PPTX reports

### Install all five skills

```bash
# Global install (available in all projects)
cp -r skills/meeting-* ~/.claude/skills/

# Or project-scoped
cp -r skills/meeting-* .claude/skills/
```

Skills included:
- `meeting-intelligence/`: pre-meeting prep
- `meeting-processor/`: transcript to structured extraction
- `meeting-vault/`: Notion storage, query, and pattern detection
- `meeting-reporter/`: Notion Tasks, emails, PDF or PPTX
- `meeting-pipeline/`: orchestrator that runs the full chain in one invocation

### First-run setup

Provisions the required Notion database properties and creates the Contacts DB if missing:

```
/meeting-setup
```

This is a one-time operation. Subsequent meetings just work.

### Verify install

```
/meeting-doctor
```

Checks MCP connectivity, DB schemas, skill versions, handoff directory. Fixes what it can, surfaces what it can't.

---

## Quick start

### Process a single meeting

```
/meeting-pipeline "Halo Foods Q1 QBR"
```

### Just extract (don't touch Notion)

```
/meeting-processor "Halo Foods Q1 QBR"
```

### Brief me on a client before a meeting

```
/meeting-intelligence prep me for Halo Foods tomorrow
```

### Query the vault

```
/meeting-vault brief me on Halo Foods
/meeting-vault what objections keep coming up
/meeting-vault who from Halo Foods have we met with
```

---

## Architecture

`/meeting-pipeline` uses the Claude Code **forked-conductor pattern**: `context: fork` in its frontmatter runs the conductor in an isolated subagent. Inside the fork, it invokes child slash commands sequentially (`/meeting-processor`, then `/meeting-vault`, then `/meeting-reporter`), then compiles one TLDR back to your main session. Your main context stays clean. None of the stage-by-stage output pollutes it.

The sibling skills coordinate through a JSON handoff contract at `.claude/handoff/meetings/`:
- `meeting-processor` writes the extraction
- `meeting-vault` reads it, adds `.vaulted.json` sidecar
- `meeting-reporter` reads both, adds `.routed.json` sidecar

Contract spec: `skills/meeting-processor/references/handoff-contract.md` (version 0.1.0).

Every stage is **independently re-runnable**. Idempotency keys on every extracted item mean retries never create duplicates in Notion. If the pipeline crashes mid-run, `/meeting-pipeline --resume latest` picks up from the failed stage.

---

## Notion databases required

The vault needs these databases under a parent page (e.g. "Meeting Intelligence Vault"):

| Database | Purpose |
|----------|---------|
| Insights | Non-obvious intelligence, categorized |
| Objections | Pushback tracking for pattern detection |
| Client Stories | SCR-format narratives for proposals |
| Lessons Learned | Institutional knowledge |
| Patterns | Cross-meeting pattern records (auto-created by Analyze mode) |
| Consultation Notes | Discovery/sales intelligence (5 sub-categories) |
| Contacts | Every meeting attendee, persisted across meetings |

Plus the existing Notion Tasks DB and Meetings DB.

All schemas: `skills/meeting-vault/references/notion-vault-schema.md`

`/meeting-setup` provisions required properties (notably `Idempotency Key` on all DBs) automatically.

---

## Privacy

Handoff JSON files contain verbatim transcript excerpts. They are **local-only**, and the install auto-adds `.claude/handoff/meetings/` to `.gitignore`. If you want to share extractions across devices or with a teammate, do so intentionally.

---

## Contributing

Current version: **0.1.0** (pre-1.0, expect breaking changes to the handoff schema).

See `skills/meeting-processor/references/handoff-contract.md` "Schema Evolution Log" for changes.

Issues, patterns to add, or extensions welcome. Fork-friendly.

---

## Troubleshooting

| Problem | Command |
|---------|---------|
| Pipeline fails mid-run | `/meeting-pipeline --resume latest` |
| Suspect something's off | `/meeting-doctor` |
| Notion API errors | `/meeting-doctor --notion` |
| Contract version mismatch | `/meeting-upgrade` |
| Want to inspect what was extracted | `cat .claude/handoff/meetings/_latest.json` |

---

## License

MIT or as specified by the distributing project.
