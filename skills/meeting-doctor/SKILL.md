---
name: meeting-doctor
description: >
  Health check for the Meeting Intelligence Pipeline. Verifies MCP connectivity, DB
  schemas, skill versions, handoff directory state, and recent pipeline run status.
  Reports problems with specific fix commands. Does NOT mutate state — read-only
  diagnostic.

  Use when: (1) pipeline behaving strangely, (2) "check my meeting pipeline", (3) after
  a Notion workspace reorganization, (4) troubleshooting a failed /meeting-pipeline run,
  (5) verifying a fresh install before processing real meetings.

  Do NOT use when: (a) first-time install — use /meeting-setup instead (doctor is
  read-only); (b) want to actually fix issues — doctor reports, setup fixes.

  Trigger verbs (owned by this skill): check, doctor, diagnose, verify, health-check,
  troubleshoot, validate-install.
---

# Meeting Pipeline Doctor

Read-only diagnostic for the Meeting Intelligence Pipeline. Reports problems and fix commands — does NOT mutate state.

## What this checks

| Category | Checks |
|----------|--------|
| MCP | Notion MCP connected and authenticated |
| Skills | All 5 pipeline skills installed (intelligence, processor, vault, reporter, pipeline) |
| Schemas | Required properties present on Tasks DB + 7 vault DBs |
| Handoff | `.claude/handoff/meetings/` exists, writable, gitignored |
| Contracts | Handoff contract version matches across all installed skills |
| Recent runs | Any stalled pipelines that could be resumed |

## Workflow

### Step 1: MCP connectivity

Run a lightweight `notion-search: { query: "Meetings" }` call. Measure response time.

| Result | Report |
|--------|--------|
| Success, <2s | ✓ Notion MCP OK |
| Success, >2s | ⚠ Notion MCP slow — may affect pipeline speed |
| Auth error | ✗ Notion MCP not authenticated → run install command |
| Timeout / connection error | ✗ Notion MCP unreachable → check network |

### Step 2: Skill inventory

For each expected skill, check `SKILL.md` exists in either `~/.claude/skills/` or `.claude/skills/`:

```
meeting-intelligence    ✓ v0.1.0 (~/.claude/skills/)
meeting-processor       ✓ v0.1.0 (~/.claude/skills/)
meeting-vault           ✓ v0.1.0 (~/.claude/skills/)
meeting-reporter        ✓ v0.1.0 (~/.claude/skills/)
meeting-pipeline        ✓ v0.1.0 (~/.claude/skills/)
meeting-setup           ✓ v0.1.0 (~/.claude/skills/)
meeting-doctor          ✓ v0.1.0 (~/.claude/skills/)
```

If any missing: report fix command (cp from source, or re-install).

### Step 3: Schema verification

For each required DB, fetch schema and verify:

**Tasks DB** must have:
- Name (title)
- Owner (person)
- Priority (select)
- Status (status)
- Idempotency Key (rich_text)

**Each vault DB** must have:
- Title / Name (title)
- Idempotency Key (rich_text)
- Plus category-specific properties from schema reference

Report any missing properties with exact fix:

```
✗ Tasks DB missing: Idempotency Key

  Fix: /meeting-setup (will add this property if Notion MCP permits,
       otherwise gives manual instructions)
```

### Step 4: Handoff directory state

```
✓ .claude/handoff/meetings/ exists (3 meetings archived)
✓ .gitignore entry present
✓ Directory writable
```

If any issue: exact fix command.

### Step 5: Contract version check

Read `contract_version` from:
- `skills/meeting-processor/references/handoff-contract.md` (source of truth)
- Each sibling skill's mentioned version in SKILL.md

Flag any mismatches:

```
✗ Version mismatch detected:
   - meeting-processor: 0.1.0
   - meeting-vault: 0.1.0
   - meeting-reporter: 0.1.1  ← upgraded ahead of others

   Fix: /meeting-upgrade  (bring all skills to same version)
```

### Step 6: Stalled pipeline detection

Scan `.claude/handoff/meetings/*.json` for any files where `pipeline_state` has partial completion:

```json
{
  "pipeline_state": {
    "extracted": true,
    "vaulted": true,
    "routed": false,  ← stopped here
    ...
  }
}
```

Report:

```
⚠ Stalled pipeline detected:
   - 2026-04-22_halo-foods-q1-qbr — stopped after vault store (routed: false)

   Fix: /meeting-pipeline --resume 2026-04-22_halo-foods-q1-qbr
```

### Step 7: Overall report

```markdown
## Meeting Pipeline Health Check

**Overall: HEALTHY** (or DEGRADED / BROKEN)

| Component | Status |
|-----------|--------|
| Notion MCP | ✓ Connected (1.2s) |
| Skills | ✓ 7/7 installed at v0.1.0 |
| Tasks DB | ✓ schema OK |
| Vault DBs | ✓ 7/7 schemas OK |
| Handoff | ✓ 3 meetings archived, 0 stalled |
| Contract | ✓ v0.1.0 consistent |

[If any issues: numbered fix list with exact commands]

### Suggested actions
  (none if healthy, or numbered fixes if problems)
```

## Flags

| Flag | Behavior |
|------|----------|
| `--notion` | Skip to Step 1 (MCP + schema only) — fast check when Notion is misbehaving |
| `--skills` | Skip to Step 2 (skill inventory only) — after install |
| `--stalled` | Skip to Step 6 (stalled pipelines only) — for recovery |
| `--verbose` | Include raw IDs and detailed check output |

## Exit behavior

Doctor is read-only — it never modifies state. It reports problems and the exact command to fix them.

To actually fix issues: `/meeting-setup` (schema + provisioning) or the specific skill command suggested in the report.
