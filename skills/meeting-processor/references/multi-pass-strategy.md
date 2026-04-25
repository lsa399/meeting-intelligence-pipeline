# Multi-Pass Extraction Strategy

5-pass framework for deep meeting transcript analysis. Informed by ORID (ICA Focused Conversation Method), validated by NLP research (Golia & Kalita BERTScore 64.98), and battle-tested against v1-to-v2 quality regression in user-story-generation-skill.

## Why Multi-Pass

Single-pass "summarize everything" produces ~500 words of lossy overview. Multi-pass with specialized prompts per category consistently produces ~2,500 words of rich, structured output — 5x richer. Academic and practitioner evidence is unanimous.

**Critical rule:** Never collapse validation/dedup into generation steps. The user-story-generation-skill v1 had explicit dedup (Step 4) and INVEST validation (Step 5) as separate passes. V2 collapsed them, trusting the LLM to handle inline. Result: measurable quality regression.

## ORID Framework Mapping

Each pass maps to an ORID level, ensuring complete cognitive coverage:

| ORID Level | Question | Pass | What It Captures |
|------------|----------|------|------------------|
| **Objective** | What happened? | Pass 1 | Facts, structure, speakers, timeline |
| **Decisional** | What will we do? | Pass 2 | Commitments, action items, to-dos |
| **Interpretive** | What does it mean? | Pass 3 | Insights, objections, lessons |
| **Reflective** | How did it feel? | Pass 4 | Stories, quotes, emotional context |
| **Meta** | Is it correct? | Pass 5 | Cross-reference, dedup, scoring |

Skipping ORID levels produces poor outcomes. Most meeting tools jump Objective to Decisional, missing Reflective and Interpretive — the richest insight layers.

---

## Pass 1: Structural Decomposition

**ORID Level:** Objective — "What happened?"
**Input:** Raw transcript
**Goal:** Create a structural map before any extraction begins.

### Instructions

1. **Detect meeting type** from participants, language, and context:
   - `client` — External attendees, client company name mentioned
   - `prospect` — Sales language, discovery questions, qualification
   - `internal` — Only team members, operational topics
   - `standup` — Short, status-update format, blockers
   - `strategy` — Long-term planning, market analysis
   - `1on1` — Two people, career/feedback/personal topics
   - `consultation` — Discovery questions, needs assessment, T.M.E. discussion, qualification criteria
   - `hiring` — Interview, candidate evaluation, portfolio review, rate/availability discussion, developer assessment

2. **Map topic segments** — Identify distinct discussion topics with approximate boundaries:
   ```
   Topic 1: [Title] — Speakers: [names] — Key: [brief note]
   Topic 2: [Title] — Speakers: [names] — Key: [brief note]
   ```

3. **Resolve speaker identities** — Map "Speaker 1", "Speaker 2" etc. to real names using:
   - Participant list (if provided)
   - Self-introductions in transcript
   - Name mentions by other speakers
   - Flag uncertain mappings with `[uncertain]`

4. **Mark decision points** — Note where explicit decisions were made or deferred.

5. **Identify information density zones** — Which sections are richest for extraction.

### Output Format

```
MEETING TYPE: [type]
PARTICIPANTS: [name1 (role/company), name2 (role/company)]
DURATION: [estimated minutes]
TOPIC MAP:
  1. [Topic title] — Speakers: [names]
  2. [Topic title] — Speakers: [names]
DECISION POINTS: [list]
HIGH-DENSITY ZONES: [topic numbers with richest content]
```

### Meeting Type Adaptive Guidance

After detecting meeting type, adjust extraction priority for subsequent passes:

| Meeting Type | Priority Categories | Minimize |
|-------------|-------------------|----------|
| Client call | Client stories, objections, action items, consultation intelligence | — |
| Prospect | Objections, insights (needs), action items, consultation intelligence | Lessons |
| Consultation | Consultation intelligence, objections, insights, action items | Client stories, lessons |
| Strategy | Strategic insights, decisions, lessons | Client stories |
| Standup | Action items, blockers (as to-dos) | Insights, stories |
| 1:1 | Action items, feedback insights, lessons | Client stories |
| Hiring | Action items, insights (candidate capabilities), objections (fit concerns), consultation intelligence (candidate eval) | Client stories, lessons |
| Internal | Action items, process insights, decisions | Client stories |

---

## Pass 2: Commitments Extraction

**ORID Level:** Decisional — "What will we do?"
**Input:** Transcript + Pass 1 structural context
**Goal:** Extract every commitment, assignment, and informal task.

### Action Item Extraction

Scan for these signal phrase patterns:

| Pattern Type | Signal Phrases | Example |
|-------------|---------------|---------|
| Direct assignment | "Can you...", "Will you...", "Please...", "I need you to..." | "Jordan, can you handle the API review?" |
| Self-assignment | "I'll...", "I'm going to...", "Let me...", "I'll take care of..." | "I'll send the proposal by Thursday" |
| Team commitment | "We need to...", "Let's...", "We should...", "Let's make sure..." | "We need to update the pricing page" |
| Deadline markers | "By [date]", "Before next [day]", "End of week", "This sprint" | "...by Friday close of business" |
| Priority signals | "This is urgent", "Top priority", "Critical", "ASAP" | "This is urgent — before the board meeting" |

### For Each Action Item, Extract:

- **action**: Verb phrase (what needs to be done)
- **owner**: Resolved name (use Pass 1 speaker map)
- **deadline**: Specific date, relative date, or "TBD"
- **priority**: high / medium / low
- **source_speaker**: Who said or assigned it
- **source_excerpt**: Verbatim transcript quote (1-2 sentences max)

### Owner Resolution Rules

1. Explicit name → use that name
2. "I" from a speaker → speaker's resolved name
3. "You" directed at someone → that person's resolved name
4. Client commitment ("We'll send you...") → "Client: [name]"
5. Ambiguous ("Someone should...") → "Unassigned" + flag for review

### Action Classification

Before confidence scoring, classify every extracted commitment. Only items classified as `new-task` proceed to scoring and task creation — everything else routes to summaries, vault, or email.

| Type | Definition | Destination |
|------|-----------|-------------|
| `new-task` | Genuine new commitment with clear deliverable + owner, not covered by existing work | Notion Tasks DB (via confidence scoring below) |
| `existing-update` | Progress/status on work already underway | Summary page "Progress & Notes" section |
| `client-action` | Something the client committed to doing | Email "Your Next Steps" section only |
| `conversational` | Quick, low-stakes verbal commitments (<5 min effort) | Omit entirely |
| `strategic` | Forward-looking ideas worth noting but not tasking | Re-route to Pass 3 as insight |

**Conversational filter phrases** — these get classified as `conversational` and filtered out:
- "I'll send that" / "I'll forward that" / "Let me send you..." (information relay)
- "I'll check on that" / "Let me look into..." (quick lookup)
- "I'll loop you in" / "I'll introduce you" (social action)
- "Sure, no problem" / "Will do" (acknowledgment)

**Existing-update signals** — classify as `existing-update`:
- "finish the...", "continue with...", "wrap up the..."
- "almost done", "halfway through", "making progress on"
- References to work previously discussed or already in progress

**Strategic signals** — classify as `strategic`:
- "We should explore...", "It might be worth...", "What if we..."
- Action is "think about" or "explore" rather than "build" or "deliver"
- No concrete deliverable or timeline attached

For each extracted item, set the `action_type` field before proceeding. Only `new-task` items continue to confidence scoring.

### To-Do Extraction

Lower-commitment items — mentioned in passing, no formal assignment:

| Pattern Type | Signal Phrases |
|-------------|---------------|
| Soft suggestion | "We should probably...", "It'd be nice to...", "When you get a chance..." |
| Future consideration | "At some point we need to...", "Eventually...", "Down the road..." |
| Minor follow-up | "Oh, and also...", "One more thing...", "Don't forget to..." |

### Confidence Scoring (Point-Based)

Score each `new-task` item 0-100 (only items that passed Action Classification above):

| Factor | Points | Rationale |
|--------|--------|-----------|
| Named assignee | +25 | Clear accountability |
| Specific deadline | +25 | Time-bound commitment |
| Concrete action verb | +20 | "Review" vs "think about" |
| Specific deliverable named | +15 | "Send the proposal" vs vague "follow up" |
| Future tense / imperative | +10 | "Will send" vs "should've sent" (reduced — too many false positives from conversational "I'll...") |
| Modal verb (must, need to) | +10 | "We need to" is often aspirational (reduced) |
| Multi-step / requires coordination | +10 | Complex work needs tracking |
| Conditional / hypothetical | -30 | "If we had more time..." |
| Past tense reflection | -20 | "We should've started earlier" |
| No clear deliverable | -15 | "Think about X" has no output artifact |
| Team commitment without single owner | -10 | "We should..." with no name rarely gets done |
| Conversational classifier match | -40 | Heavily penalize "I'll send that" type items that slipped past classification |

### Routing by Score

| Score | Route | Action |
|-------|-------|--------|
| 80-100 | `notion-tasks` | Auto-create as task |
| 60-79 | `review` | Create with "needs review" flag |
| 40-59 | `summary` | Summary page "Possible Tasks" section for human decision |
| <40 | `discard` | Log for audit, do not create |

---

## Pass 3: Intelligence Extraction

**ORID Level:** Interpretive — "What does it mean?"
**Input:** Transcript + Pass 1 structural context
**Goal:** Extract insights, objections, and lessons learned.

### Insight Extraction (8 Categories)

See `extraction-taxonomy.md` §Category 4 for complete signal phrases per category.

For each insight:
- **insight**: Clear, actionable statement (not just restating what was said)
- **category**: market / product / process / client / team / financial / strategic / technical
- **source_speaker**: Who expressed it
- **source_excerpt**: Verbatim quote
- **why_it_matters**: 1-2 sentences on significance
- **confidence**: 0-100 (explicit statement = high; inference from context = lower)

### Objection Extraction

Signal phrases: "I'm not sure about...", "The concern is...", "But what about...", "That won't work because...", "The problem with that is...", "I disagree...", "Have we considered..."

For each objection:
- **objection**: Clear statement of the concern
- **raised_by**: Person or role
- **context**: What prompted it
- **resolution**: How addressed, or "Unresolved"
- **status**: resolved / unresolved / deferred
- **severity**: blocking / significant / minor
- **source_excerpt**: Verbatim quote

### Lesson Learned Extraction

Signal phrases: "We learned that...", "Turns out...", "Next time we should...", "In hindsight...", "The mistake was...", "What worked was...", "I didn't expect...", "Surprisingly..."

For each lesson:
- **lesson**: Clear statement
- **why_it_matters**: Impact and significance
- **transferable_to**: Other contexts where this applies
- **source_excerpt**: Verbatim quote

### Consultation Intelligence Extraction (Category 8)

**Only run when:** Meeting type is `consultation`, `prospect`, or `client` AND discovery/needs-assessment language is detected.

See `extraction-taxonomy.md` §Category 8 for complete schema, signal phrases, and T.M.E. classification.

Scan for the 5 consultation sub-categories:

| Sub-Category | What to Look For | Key Signal Phrases |
|-------------|-----------------|-------------------|
| **Primary Challenges** | Problems classified by Time/Money/Energy impact | "We spend hours on...", "It costs us too much...", "My team is burned out..." |
| **Dream Outcome** | Ambitious best-case scenarios | "In a perfect world...", "The dream would be...", "What I really want is..." |
| **Current Efforts** | What they're already doing (working or failing) | "Right now we're using...", "We've tried...", "That didn't work because..." |
| **Bigger Picture** | Mission, strategic drivers, growth plans | "Our mission is...", "In 5 years we want to...", "What sets us apart is..." |
| **Tech Stack** | Tools, platforms, who uses them | "We use [tool] for...", "Our stack is...", "We're looking to replace..." |

For each consultation item:
- **content**: The intelligence captured
- **sub_category**: challenges / dream_outcome / current_efforts / bigger_picture / tech_stack
- **tme_classification**: time / money / energy (challenges only)
- **source_speaker**: Who said it (should be the client/prospect, not the sales team)
- **source_excerpt**: Verbatim quote
- **confidence**: 0-100 (explicit client statement = high; inference = lower)

**Quality check:** Consultation intelligence should be **client-sourced** — what the client said about their own situation, not the sales team's assumptions about the client.

---

## Pass 4: Narrative Extraction

**ORID Level:** Reflective — "How did it feel?"
**Input:** Transcript + Pass 1 structural context
**Goal:** Extract client stories, direct quotes, and summaries.

### Client Story Extraction (SCR Framework)

Signal phrases: "Remember when we...", "The client said...", "Before/after...", "We tried X and it...", "Last time we...", emotional language, specific numbers, temporal markers.

For each story:
- **title**: Descriptive title
- **client**: Client name or "[Anonymous]"
- **situation**: Starting state — what was happening before
- **complication**: What changed, what went wrong, what challenge arose
- **resolution**: How resolved, outcome achieved
- **story_type**: success / challenge / transformation / testimonial
- **usable_in**: proposal / case-study / marketing / training
- **key_quote**: Direct quote that captures the story
- **metrics**: Numbers, percentages, timeframes (if mentioned)
- **confidence**: 0-100

**SCR calibration** (from Barbara Minto):
- Audience unaware of problem → Problem goes in Complication
- Audience knows problem → Problem in Situation, causes in Complication
- Audience knows causes → Everything in Situation, projected impact in Complication

### Summary Generation

Generate three summary variants:

1. **Executive Summary** (3-5 sentences) — Purpose, key decisions, critical outcomes. For someone who wasn't there.
2. **Detailed Summary** — Topic-by-topic breakdown using Pass 1 structure. Include nuance and context.
3. **Client-Facing Summary** (if client meeting) — Professional tone, commitments and next steps only. Omit internal deliberation, pricing talk, internal concerns.

### Direct Quote Extraction

Capture memorable, quotable statements — the kind worth referencing later:
- Strong opinions or positions
- Surprising revelations
- Client feedback verbatim
- Decision rationale in the speaker's own words

---

## Pass 5: Synthesis & QA

**ORID Level:** Meta — "Is it correct?"
**Input:** All outputs from Passes 1-4
**Goal:** Cross-reference, deduplicate, assign final confidence scores, add metadata.

### Step 1: Deduplication

Scan all extracted items for overlaps:
- Same action item captured in Pass 2 and mentioned in a Pass 4 story → merge, keep richer version
- Same insight captured as both an insight and a lesson → decide primary category, cross-reference
- Same quote used in multiple items → fine (quotes can repeat), but item text should not duplicate

### Step 2: Cross-Reference Validation

- Every action item should trace back to a topic in Pass 1
- Objections should connect to the topic/decision they pertain to
- Client stories should link to the client mentioned in Pass 1 participants

### Step 2b: Existing Work Awareness

For each `new-task` item, add a `project_context` hint field based on transcript context:

| Value | Meaning |
|-------|---------|
| `standalone` | Genuinely new work — no overlap with topics discussed as ongoing |
| `likely-related:[workstream/topic name]` | Sounds like it belongs under existing work, based on topic overlap from Pass 1 |

**How to determine:** Cross-reference each action item against the topic segments from Pass 1. If a topic was discussed as ongoing work (progress updates, status checks), and an action item falls within that topic's scope, mark it `likely-related` with the topic name.

This does NOT query Notion during extraction. It adds a hint based on transcript context that meeting-reporter can use during routing to flag items that might duplicate existing project structure.

### Step 3: Final Confidence Scoring

Review scores from Pass 2-4. Adjust based on cross-pass evidence:
- Item appears in multiple passes → confidence +10
- Item contradicts another pass finding → flag for review, confidence -15
- Item has no source excerpt → confidence -20

### Step 4: Routing Annotations

Tag every item with its destination:
- `route: notion-tasks` — Action items and to-dos for meeting-reporter
- `route: vault-insights` — Insights for meeting-vault
- `route: vault-objections` — Objections for meeting-vault
- `route: vault-stories` — Client stories for meeting-vault
- `route: vault-lessons` — Lessons for meeting-vault
- `route: vault-consultation` — Consultation intelligence for meeting-vault
- `route: summary` — Summaries for meeting-reporter

### Step 5: Metadata Envelope

Wrap the complete extraction in metadata:

```
meeting_id: [generated or from source]
title: [meeting title]
date: [ISO 8601]
duration_minutes: [estimated]
participants: [list with roles]
meeting_type: [from Pass 1]
extraction_mode: deep
passes_completed: 5
processed_date: [today ISO 8601]
item_counts:
  action_items: [n]
  todos: [n]
  insights: [n]
  objections: [n]
  client_stories: [n]
  lessons_learned: [n]
  consultation_intelligence: [n]
  summaries: 3
```

---

## Quick Mode (Single Pass)

For short meetings or when speed matters. Extract all 8 categories in one pass using the full template from `templates/meeting-extraction-template.md`. Skip dedup pass — accept lower extraction depth for faster turnaround.

Apply meeting type detection first (even in quick mode) to prioritize categories.

## Focused Mode

Run only the passes relevant to the user's request:

| User Says | Passes to Run |
|-----------|--------------|
| "Just action items" | 1 (for context) + 2 |
| "Insights and patterns" | 1 + 3 |
| "Client stories" | 1 + 4 (narrative only) |
| "Summary and action items" | 1 + 2 + 4 (summary part) |
| "Everything about objections" | 1 + 3 (objections only) |

Always run Pass 1 first — structural context improves every other pass.

## Long Transcript Handling

For meetings over 60 minutes or transcripts exceeding context limits:

1. **Segment by topic boundaries** from Pass 1 (never arbitrary chunks)
2. **Process segments in parallel** — each segment gets Passes 2-4
3. **Combine segment outputs** before running Pass 5 (synthesis)
4. **Pass 5 handles cross-segment dedup** and consistency

This is recursive sectional summarization — validated by academic NLP research for preserving long-range dependencies.
