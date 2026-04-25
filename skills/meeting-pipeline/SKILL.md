---
name: meeting-pipeline
description: >
  ORCHESTRATE the full Meeting Intelligence Pipeline end-to-end in one invocation.
  Chains /meeting-processor → /meeting-vault → /meeting-reporter sequentially inside
  a forked context, then compiles one clean TLDR. Main session stays uncluttered —
  all stage output lives in the fork.

  Use when: (1) process a meeting from transcript to Notion tasks + summary in one go,
  (2) "run the full pipeline", (3) "auto-fire the meeting pipeline", (4) resume a
  crashed run via --resume.

  Do NOT use when: (a) only want EXTRACTION — use /meeting-processor alone; (b) only
  want to QUERY the vault — use /meeting-vault query; (c) preparing for an UPCOMING
  meeting — use /meeting-intelligence; (d) routing already-extracted data.

  Trigger verbs: pipeline, full-process, end-to-end, run-all, orchestrate, chain.

context: fork
argument-hint: "[meeting-ref] [--resume <slug>]"
---

# Meeting Pipeline Conductor

You are running the full Meeting Intelligence Pipeline. Execute each stage in order, then compile a single TLDR for the main session.

## Prerequisites (abort if not met)

- Notion MCP connected
- All four sibling skills installed: `meeting-processor`, `meeting-vault`, `meeting-reporter`, `meeting-setup`
- `.claude/handoff/meetings/` directory exists (create if not)

If any prerequisite is missing, abort and tell the user to run `/meeting-setup` first.

## Stages

**Stage 1 — Extract**

Run `/meeting-processor <meeting-ref>`. This writes the handoff JSON at `.claude/handoff/meetings/{YYYY-MM-DD}_{slug}.json` with 8 extraction categories, participants, and idempotency keys. Contract spec: `../meeting-processor/references/handoff-contract.md` (v0.1.0).

**Stage 2 — Store to vault**

Run `/meeting-vault store`. Reads the handoff JSON via `_latest.json` pointer. Upserts contacts, creates vault pages with idempotency keys (safe to retry), writes `.vaulted.json` sidecar.

**Stage 3 — Route to Notion**

Run `/meeting-reporter route`. Reads the handoff JSON, creates Tasks (idempotency-protected), creates summary page under the client's Topic page, updates the meeting record. Writes `.routed.json` sidecar.

**Stage 4 — Email (conditional)**

If meeting type is `client`, `prospect`, or `consultation`, run `/meeting-reporter email`. Pulls vault context for continuity. Produces a draft only — never sends. Skip this stage for internal / standup / strategy / 1on1 / hiring meetings.

## Resume mode

If invoked with `--resume <slug>` (or `--resume latest` which reads `_latest.json`):
- Read the handoff JSON
- Skip stages where `pipeline_state.{extracted|vaulted|routed}` is `true`
- Start from the first `false` stage
- Idempotency keys in the sibling skills make partial retries safe automatically

## Output — compile a single TLDR

After all stages complete, return to the main session with ONE compiled summary:

```
## Pipeline Complete — {meeting title}

**Meeting:** {title} ({type}) — {date}
**Handoff:** `.claude/handoff/meetings/{slug}.json`

### Extracted
- Action items: {n} ({n auto-routed}, {n review-flagged})
- Insights / objections / stories / lessons: {n total across vault}
- Contacts: {n upserted} ({n new}, {n existing})

### Routed to Notion
- Tasks created: {n} (idempotent-skipped: {n})
- Summary page: {notion-url}
- Meeting record: updated (Processed = true)

### Email
{if drafted}: Client recap drafted — review before sending
{if skipped}: None (meeting type = {type})

### Manual follow-ups
- [Any owner-ambiguous tasks, unlinked items, rate-limit retries]
```

Keep under 300 words. Do not expand individual item contents — the handoff JSON on disk is the full record if the user wants detail.

## On failure

If any stage fails:
- Log the failure concisely (which stage, error type)
- Do NOT attempt aggressive recovery — the handoff JSON on disk preserves state
- Report to the user with the exact resume command: `/meeting-pipeline --resume {slug}`
- Idempotency keys guarantee the retry will not create duplicates
