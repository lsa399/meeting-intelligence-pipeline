# Meeting Intelligence Pipeline

You ran a meeting. Got action items, insights, objections, maybe a client story worth using in a proposal. The action items might make it to Notion. The rest dies in a transcript file. None of it compounds. Six months in, the third meeting with the same client starts from the same blank slate as the first.

This is a bundle of seven Claude Code skills that fixes that. You hand it a transcript: yours, from Notion AI, Granola, Fellow, or pasted text. No meeting recorder subscription needed. The pipeline does the rest:

- Fills your Notion vault with insights, objections, client stories, lessons learned, and consultation intelligence
- Upserts every attendee to a Contacts database, so the question "who from Halo Foods have we met with" has an answer
- Creates Notion Tasks with the right owner, priority, and due date
- Writes a meeting summary page under the client's Topic page
- Drafts a recap email if the meeting was a client or prospect call

Your main session sees one TLDR back. Everything else stays in a forked subagent. Every extracted insight ends up in your Notion vault, queryable from inside Claude Code.

Setup is one command. `/meeting-setup` builds every database, property, and `.gitignore` entry the pipeline needs, using schemas baked directly into the skill. You do not configure anything by hand.

```
/meeting-pipeline "Halo Foods Q1 QBR"
```

That is what running it looks like once setup is done.

## What `/meeting-setup` does for you

The setup wizard is the part that makes this practical. Point it at your Notion workspace and it runs nine idempotent steps:

1. Verifies Notion MCP is connected
2. Finds or creates a "Meeting Intelligence Vault" parent page
3. Discovers any vault databases you already have
4. Creates the ones that are missing, using exact schemas baked into the skill: Insights, Objections, Client Stories, Lessons Learned, Patterns, Consultation Notes, Contacts
5. Adds an `Idempotency Key` rich_text property to your Tasks DB and all seven vault DBs
6. Discovers your team members' Notion User IDs and confirms them with you
7. Writes `~/.claude/meeting-intelligence/workspace.json` at `chmod 600` with every discovered ID
8. Ensures `.claude/handoff/meetings/` exists and is in `.gitignore`
9. Runs a dry-run smoke test against the pipeline

Every step is idempotent. If a property gets deleted by accident, run `/meeting-setup` again and it backfills only what's missing. Existing databases are never recreated.

The schemas are defined in `skills/meeting-vault/references/notion-vault-schema.md` (in the cloned repo, not in your `~/.claude/skills/` install destination). Open the file before you run the wizard if you want to see exactly what each database will look like. Property types, options, relations, all spelled out.

## Eight meeting types, five downstream shifts

The pipeline does not treat all meetings the same. Pass 1 of the processor detects what kind of meeting you fed it. Eight types: `client`, `prospect`, `consultation`, `hiring`, `internal`, `standup`, `strategy`, `1on1`.

Once detected, the type cascades. Five different downstream behaviours change:

| Stage | What changes per type |
|---|---|
| Processor | Which extraction categories get prioritised vs minimised. Hiring meetings swap Discovery Profile for Candidate Evaluation (background, gaps, goals, tech stack). Standups skip narratives. Strategy meetings prioritise insights and patterns. |
| Vault | Which databases receive writes. Hiring meetings populate Consultation Notes with adapted sub-categories. Internal meetings skip Client Stories and Objections. |
| Reporter (email mode) | Client meeting = Client Recap. Prospect = Prospect Follow-Up. Strategy = Executive Brief. Standup, 1on1 = skip unless explicitly requested. |
| Reporter (report mode) | Standup = 3-slide minimal deck. Consultation = 5-category PDF brief. Strategy = full report with strategic implications. Client = full PDF with client stories. |
| Intelligence (prep) | Different prep template per type. Different vault queries (client meetings hit all 6 vault DBs; 1on1 hits Tasks + Insights only). Different participant classification rules. |

Pass 1 detects once. Everything downstream adapts. The default is not a generic "meeting summary".

## The pre-meeting intelligence skill

`/meeting-intelligence` runs before the meeting, not after. Two documents come out.

**The internal pre-read** shows everything the vault knows about the people, the relationship, and the work in flight:

- Relationship timeline from the Meetings DB, every prior interaction with this client
- Discovery profile from Consultation Notes, structured around T.M.E. (Time / Money / Energy challenges) plus dream outcome, current efforts, bigger picture, tech stack
- Open objections with recommended response strategies
- Active commitments from the Tasks DB, with overdue items flagged
- Client-specific insights from prior meetings, ranked by confidence
- Relevant client stories pre-selected to reference if the moment fits
- Lessons learned tagged with this client or industry

**The external agenda** is calibrated by all of that and reveals none of it. The audience never sees the agenda was vault-informed. They just feel it was prepared properly.

Process meetings for six months. Then walk into a check-in with a client you have not seen for a quarter. The pre-read tells you what you would otherwise have forgotten: the overdue commitment from March, the unresolved pricing objection, and a quote from their last consultation that should anchor the discussion.

None of that surfaces by hand.

## The seven skills

| Skill | Job |
|---|---|
| `/meeting-intelligence` | Pre-meeting prep. Pulls historical context from the vault before you walk in. Generates internal pre-read + external agenda. |
| `/meeting-processor` | Extracts 8 categories from a transcript using a 5-pass strategy with confidence scoring. Writes a handoff JSON the rest of the pipeline consumes. |
| `/meeting-vault` | Stores extractions in Notion. Queries the vault (client briefs, contact history, weekly digest). Detects cross-meeting patterns. |
| `/meeting-reporter` | Routes Tasks to Notion. Writes the summary page. Drafts client emails. Generates PDF or PPTX reports via file-factory. |
| `/meeting-pipeline` | Orchestrates the full chain in a forked subagent. One invocation, one TLDR. |
| `/meeting-setup` | First-run wizard. Provisions Notion DBs, properties, and config. Idempotent. |
| `/meeting-doctor` | Read-only health check. Verifies MCP, DB schemas, skill versions, stalled pipelines. |

Each skill works standalone. You can run the processor without the vault. You can run the vault store without the reporter. The pipeline orchestrator chains them together when you want one-shot processing, but the components are not bound to each other.

## Install

The full sequence. Run once, top to bottom.

**1. Get the bundle on your machine.** Either clone the repo:

```bash
git clone https://github.com/lsa399/meeting-intelligence-pipeline.git
cd meeting-intelligence-pipeline
```

Or download the zip from the GitHub releases page, unzip it, and `cd` into the folder.

**2. Install the seven skills.**

```bash
./install.sh global
```

That copies the skills into `~/.claude/skills/` so they work in every project. If you want them in one project only, run `./install.sh project /path/to/your/project` instead.

**3. Authenticate Notion MCP** if you have not already:

```bash
claude mcp add --transport http --scope user notion https://mcp.notion.com/mcp
```

**4. Run the setup wizard.** From inside Claude Code:

```
/meeting-setup
```

The wizard discovers your Notion workspace, creates any of the seven vault databases that are missing, adds an `Idempotency Key` property to your Tasks DB and all vault DBs, and writes a workspace config file at `~/.claude/meeting-intelligence/workspace.json`.

**5. Verify everything is wired up.**

```
/meeting-doctor
```

**6. Run your first pipeline** against the sample transcript (does not write to Notion):

```
/meeting-pipeline --dry-run "Halo Foods Q1 QBR"
```

After that, point it at a real meeting:

```
/meeting-pipeline "your meeting title"
```

The pipeline searches your Notion AI meeting notes for a meeting matching the title. If you use Granola or Fellow, it falls back to those. You can also pass a path to a transcript file directly, or paste the transcript text into the conversation when prompted.

## Architecture

Four patterns make this pipeline work.

### Forked conductor

`meeting-pipeline` carries `context: fork` in its frontmatter. The whole orchestrator runs in an isolated subagent. Inside the fork, it invokes `/meeting-processor`, `/meeting-vault`, and `/meeting-reporter` as explicit slash commands and compiles their output into one TLDR back to your main session. The 5-pass extraction in the processor is the heaviest stage; it lives entirely inside the fork. None of that token cost lands in your main session.

### Handoff JSON contract

Every stage writes a JSON file at `.claude/handoff/meetings/{date}_{slug}.json`. The processor writes the primary file. The vault writes a `.vaulted.json` sidecar after Notion pages exist. The reporter writes a `.routed.json` sidecar after Tasks are created. A `_latest.json` pointer always points to the most recent extraction.

The contract spec is at `skills/meeting-processor/references/handoff-contract.md`, version 0.1.0. It defines:

- Schema for the primary extraction file (8 categories, participants, pipeline_state, routing summary)
- Sibling file schemas for vaulted and routed states
- Idempotency key format: `{slug}_{date}_{category}_{nnn}`
- Versioning rules (pre-1.0 expects breaking changes; consumers fail loud on major version mismatch)
- Atomic write requirement (tmp-then-rename) for `_latest.json` and all sidecar files

The state lives on disk. `/clear` does not lose it. Conversation context running out does not lose it. The pipeline survives Claude Code restarts.

### Idempotency keys

Every extracted item carries `{slug}_{date}_{category}_{nnn}`. The setup wizard adds an `Idempotency Key` rich_text property to your Tasks DB and all seven vault DBs. Before any write, the pipeline queries the destination DB for an existing page with that key. If found, skip and log "already-routed". If not, create.

Means a partial-failure retry creates only the missing pages, never duplicates. If your network drops halfway through 12 inserts, retrying creates the missing 4. Notion rate limits at roughly 8 parallel calls, so partial failures are not theoretical; this is the protection that makes the pipeline trustworthy at scale.

### Read-only doctor

`/meeting-doctor` never mutates state. Its job is to report what's broken and tell you the exact command to fix it. It checks:

- MCP connectivity (with response time)
- All seven skills installed at compatible versions
- Tasks DB and 7 vault DBs have required properties (especially Idempotency Key)
- Handoff directory exists, is writable, and is in `.gitignore`
- Handoff contract version consistency across installed skills
- Any stalled pipelines (where `pipeline_state.routed === false`) with the resume command

Setup fixes. Doctor reports. Two roles, deliberately split, so a health check cannot silently change your Notion workspace.

## The 5-pass extraction

The processor's deep mode runs five sequential passes over the transcript. Each pass maps to an ORID cognitive level (Objective, Decisional, Interpretive, Reflective, Meta).

| Pass | Name | ORID | Extracts |
|---|---|---|---|
| 1 | Structural Decomposition | Objective | Topics, speakers, decision points, meeting type |
| 2 | Commitments | Decisional | Action items + to-dos with owners, deadlines, point-based confidence |
| 3 | Intelligence | Interpretive | Insights (8 categories), objections, lessons, consultation intelligence |
| 4 | Narratives | Reflective | Client stories (SCR format), key quotes, 3 summary variants |
| 5 | Synthesis & QA | Meta | Cross-reference, dedup, final confidence scores, routing tags |

Single-pass extraction produces about 500 words of lossy overview. Five-pass produces about 2,500 words with rich structure. The validation pass is never collapsed into generation; that regression has been measured in adjacent skill work.

### Confidence scoring

Each action item gets a 0-100 score based on extraction signals:

| Factor | Points |
|---|---|
| Named assignee | +25 |
| Specific deadline | +25 |
| Concrete action verb | +20 |
| Specific deliverable named | +15 |
| Future tense / imperative | +10 |
| Modal verb (must, need to) | +10 |
| Multi-step / requires coordination | +10 |
| Conditional / hypothetical | -30 |
| Past tense reflection | -20 |
| No clear deliverable | -15 |
| Team commitment without single owner | -10 |
| Conversational classifier match | -40 |

Routing thresholds: 80+ auto-creates a task, 60-79 creates with a review flag, 40-59 goes to the summary page as "Possible Tasks", below 40 gets discarded. Thresholds are tuned to keep your Tasks DB usable; high-confidence items make it in cleanly, ambiguous ones land where you can review them, conversational noise gets dropped.

### Action classification

Every commitment is classified before scoring runs:

| Type | Destination |
|---|---|
| `new-task` | Confidence scoring → Notion Tasks DB |
| `existing-update` | Summary page "Progress & Notes" |
| `client-action` | Email "Your Next Steps" section |
| `conversational` | Omitted (quick verbal commitments under 5 minutes effort) |
| `strategic` | Re-routed to Pass 3 as an insight |

Means you do not get a Notion task for "I'll send you that link in a sec" or "we should think about that more". The processor reads commitments in their context.

## Cross-meeting pattern detection

Once you have at least three processed meetings in the vault, `/meeting-vault analyze` runs four algorithms over the data:

- **Recurring Topics**: themes mentioned across multiple meetings, ranked by frequency
- **Recurring Objections**: the same concern raised by different people or the same person across time
- **Client Trends**: shifts in tone, frequency, or content for a specific client
- **Insight Clusters**: insights that share tags or categories across unrelated meetings

Detects "this objection has come up in four different client calls" or "three of our last five strategy meetings raised the same systemic blocker". Writes patterns to a Patterns DB so future prep sessions reference them automatically.

The third meeting with a client does not look like the first.

## Notion databases

The setup wizard creates these under a parent page (called "Meeting Intelligence Vault" by default; you can rename):

| Database | Purpose | Key Properties |
|---|---|---|
| Insights | Categorised, searchable intelligence from meetings | Title, Category (8 types), Confidence, Source Quote, Why It Matters, Meeting, Client, Tags, Idempotency Key |
| Objections | Pushback tracking for pattern detection | Title, Raised By, Status, Severity, Resolution, Meeting, Client, Idempotency Key |
| Client Stories | SCR-format narratives for proposals and case studies | Title, Story Type, Situation, Complication, Resolution, Metrics, Usable In, Idempotency Key |
| Lessons Learned | Institutional knowledge with transferability tags | Lesson, Why It Matters, Transferable To, Tags, Idempotency Key |
| Patterns | Cross-meeting pattern records (auto-generated by Analyze mode) | Title, Pattern Type, Occurrences, Status |
| Consultation Notes | Discovery intelligence in 5 configurable sub-categories | Content, Sub-Category, T.M.E. Class, Confidence, Client |
| Contacts | Every attendee, persisted across meetings | Name, Email, Company, Role, Meeting Count, First Seen, Last Seen, Notion User ID |

Plus your existing Tasks DB and Meetings DB, which the wizard adds the `Idempotency Key` property to.

You do not need to create any of these yourself. `/meeting-setup` does it.

## Privacy

Handoff JSON files at `.claude/handoff/meetings/` contain verbatim transcript excerpts. The pipeline auto-adds that path to `.gitignore` on first run. `workspace.json` lives at `~/.claude/meeting-intelligence/workspace.json` with `chmod 600` and contains your Notion database UUIDs.

Email mode adds a continuity footer to drafts (last meeting date, open objections, outstanding commitments). That footer is internal-only and stays out of the email body sent to the client.

If you want to share extractions across devices or with a teammate, do so intentionally. Do not paste handoff JSON into shared chat without scrubbing it first.

## Try it

A fictional sample transcript is at `examples/sample-transcript.md`. Halo Foods Q1 QBR, 28 minutes, exercises every extraction category. Use it for a first dry run:

```
/meeting-pipeline --dry-run "Halo Foods Q1 QBR"
```

The dry run does not write to Notion. After that, run for real:

```
/meeting-pipeline "Halo Foods Q1 QBR"
```

Walk through the TLDR and see what fell out.

## What this is and is not

This is a meeting-to-Notion pipeline for people who already use Notion as their operational hub. It assumes you have a Tasks DB, a Meetings DB, and Topic pages where clients live.

This is not a meeting recorder, a calendar app, or a transcription service. Bring your own transcript from Notion AI, Granola, Fellow, or pasted text.

This does not auto-send emails. Email mode produces a draft you review before sending. The pipeline writes Notion pages without asking, but every page is idempotency-protected, and `/meeting-pipeline --dry-run` shows you the plan first.

If you already have your own meeting flow and just want one piece (the extractor, the vault, the reporter), each skill works standalone.

## Versioning

Currently 0.1.0. The handoff JSON contract is pre-1.0, so breaking changes are possible. Run `/meeting-doctor` after any skill update to catch version mismatches. Major version bumps come with a `/meeting-upgrade` migration command.

## License

MIT. See `LICENSE`.
