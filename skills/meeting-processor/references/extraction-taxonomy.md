# Extraction Taxonomy

Complete schemas, signal phrase tables, and extraction guidance for all 8 meeting intelligence categories. Every extracted item must include traceability fields: `source_speaker`, `source_excerpt`, `confidence` (0-100).

---

## Category 1: Summaries

Three variants generated per meeting. No traceability fields needed — summaries are synthesized, not extracted from single utterances.

### Executive Summary
- 3-5 sentences: purpose, key decisions, critical outcomes
- Written for someone who wasn't in the meeting
- No jargon, no names unless decision-makers
- Include: what was decided, what's happening next

### Detailed Summary
- Topic-by-topic breakdown following the structural map from Pass 1
- Include nuance, context, and reasoning behind decisions
- Note topic transitions and which participants drove each section
- Capture minority opinions and unresolved threads

### Client-Facing Summary
- Generate only for client/prospect meetings
- Professional tone, focused on commitments and next steps
- Omit: internal deliberation, pricing discussions, internal concerns, competitive analysis
- Frame everything from client's perspective ("We'll deliver..." not "We decided to...")

---

## Category 2: Action Items

Explicit commitments with clear accountability.

### Schema

| Field | Type | Description |
|-------|------|-------------|
| action | string | Verb phrase — what needs to be done |
| owner | string | Resolved person name |
| deadline | string | Specific date, relative date, or "TBD" |
| priority | enum | high / medium / low |
| action_type | enum | new-task / existing-update / client-action / conversational / strategic |
| confidence | number | 0-100 point-based score (only scored for `new-task` items) |
| project_context | string | `standalone` or `likely-related:[topic]` — added in Pass 5 |
| source_speaker | string | Who said or assigned it |
| source_excerpt | string | Verbatim transcript quote (1-2 sentences) |
| routing | enum | notion-tasks / review / summary / discard |

### Signal Phrase Table

| Pattern | Phrases | Confidence Boost |
|---------|---------|-----------------|
| Direct assignment | "Can you...", "Will you...", "Please...", "I need you to...", "Your job is to..." | +20 (named assignee) |
| Self-assignment | "I'll...", "I'm going to...", "Let me...", "I'll take care of..." | +15 (self-accountability) |
| Team commitment | "We need to...", "Let's...", "We should...", "Let's make sure..." | +5 (no single owner) |
| Deadline marker | "By [date]...", "Before next [day]...", "End of week...", "This sprint..." | +25 (time-bound) |
| Urgency | "ASAP", "Top priority", "Critical", "Before the board meeting" | +10 (high priority signal) |
| Weak / hypothetical | "If we had time...", "Maybe we could...", "It would be nice if..." | -30 (not a commitment) |
| Past tense | "We should've...", "I wish we had...", "Last time we didn't..." | -20 (reflection, not action) |

### Distinguishing Actions, To-Dos, and Non-Tasks

Classification happens BEFORE confidence scoring. Only `new-task` items proceed to scoring.

| Factor | Action Item (`new-task`) | To-Do | Non-Task (`existing-update` / `client-action` / `conversational` / `strategic`) |
|--------|------------|-------|----------|
| Commitment level | Explicit promise | Mentioned in passing | Varies — may sound committed but lacks real deliverable |
| Owner | Named or self-assigned (team member) | Vague or "someone" | Client-owned, or no owner needed |
| Deliverable | Clear output artifact | Vague output | No artifact, or artifact already exists |
| Deadline | Stated or implied | None | N/A |
| Language | "Will build", "must deliver" | "Should probably", "eventually" | "I'll send that", "almost done with", "we should explore" |
| Confidence threshold | 60+ creates task | <60 | Not scored — routed by classification |
| Destination | Notion Tasks DB | Notion Tasks (low priority) | Summary page, email, vault, or omitted |

---

## Category 3: To-Dos

Informal tasks without hard accountability. Lower stakes, no deadline pressure.

### Schema

| Field | Type | Description |
|-------|------|-------------|
| todo | string | What needs to happen |
| suggested_owner | string | Who would likely handle this, or "Anyone" |
| category | enum | admin / research / follow-up / misc |
| confidence | number | 0-100 |
| source_speaker | string | Who mentioned it |
| source_excerpt | string | Verbatim quote if available |
| routing | string | notion-tasks (low priority) |

### Signal Phrase Table

| Pattern | Phrases |
|---------|---------|
| Soft suggestion | "We should probably...", "It'd be nice to...", "When you get a chance..." |
| Future consideration | "At some point...", "Eventually...", "Down the road..." |
| Minor follow-up | "Oh, and also...", "One more thing...", "Don't forget to..." |
| Nice-to-have | "Bonus if we could...", "Cherry on top would be..." |

---

## Category 4: Insights

Intelligence extracted from discussion — non-obvious observations, patterns, or signals worth preserving.

### Schema

| Field | Type | Description |
|-------|------|-------------|
| insight | string | Clear, actionable statement (not restating what was said) |
| category | enum | market / product / process / client / team / financial / strategic / technical |
| confidence | number | 0-100 |
| source_speaker | string | Who expressed it |
| source_excerpt | string | Verbatim quote |
| why_it_matters | string | 1-2 sentences on significance |
| tags | string[] | Keywords for cross-meeting search |
| routing | string | vault-insights |

### Signal Phrase Table by Category

| Category | Signal Phrases | Example |
|----------|---------------|---------|
| **Market** | "The market is...", "Competitors are...", "Pricing trends show...", "Industry is moving toward..." | "Their competitor just launched a free tier" |
| **Product** | "Clients keep asking for...", "The feature that matters most...", "Usage data shows...", "Nobody uses..." | "Clients keep asking for a mobile app" |
| **Process** | "We waste time on...", "The bottleneck is...", "What if we automated...", "Our process breaks when..." | "We waste 2 hours per client on manual reports" |
| **Client** | "They seemed frustrated about...", "The client really values...", "What matters to them is...", "They don't care about..." | "They seemed frustrated about response times" |
| **Team** | "We're stretched thin on...", "Skills gap in...", "The team excels at...", "We need to hire for..." | "We're stretched thin on frontend work" |
| **Financial** | "Budget was tighter than...", "Revenue from X is...", "Cost per acquisition...", "Margins on..." | "Budget was tighter than expected this quarter" |
| **Strategic** | "We should consider moving into...", "The long-term play is...", "Partnership opportunity with...", "Our positioning should be..." | "We should consider moving into the healthcare vertical" |
| **Technical** | "The API can't handle...", "Architecture won't scale for...", "We should migrate to...", "Technical debt in..." | "The API can't handle concurrent batch uploads" |

### Quality Filter

An insight must be:
- **Non-obvious** — Not just restating what was said
- **Actionable** — Someone could act on this information
- **Specific** — Includes concrete details, not vague generalities
- **Sourced** — Has a verifiable source excerpt

---

## Category 5: Objections

Pushback, concerns, resistance, or disagreements — whether from clients, prospects, or team members.

### Schema

| Field | Type | Description |
|-------|------|-------------|
| objection | string | Clear statement of the concern |
| raised_by | string | Person or role |
| context | string | What prompted this objection |
| resolution | string | How addressed, or "Unresolved" |
| status | enum | resolved / unresolved / deferred |
| severity | enum | blocking / significant / minor |
| confidence | number | 0-100 |
| source_speaker | string | Who raised it |
| source_excerpt | string | Verbatim quote |
| routing | string | vault-objections |

### Signal Phrase Table

| Pattern | Phrases |
|---------|---------|
| Direct objection | "I disagree...", "That won't work because...", "The problem with that is..." |
| Concern | "I'm not sure about...", "The concern is...", "What worries me is..." |
| Challenge | "But what about...", "Have we considered...", "What if [negative]..." |
| Resistance | "We've always done it this way...", "That's too risky...", "We don't have the resources..." |
| Skepticism | "I'm not convinced...", "Prove it...", "Where's the evidence..." |

### Severity Assessment

| Level | Definition | Example |
|-------|-----------|---------|
| **Blocking** | Could prevent deal/project from proceeding | "We can't sign without SOC 2 compliance" |
| **Significant** | Needs to be addressed but not a showstopper | "The timeline feels aggressive" |
| **Minor** | Noted but not a real concern | "Would be nice if the UI were prettier" |

### Common Objection Patterns (for cross-meeting analysis)

Track these recurring patterns across meetings:
- Price/cost, timeline/deadline, trust/credibility
- Scope (too much / too little), technical feasibility
- Resource constraints, change resistance, competitor comparison

---

## Category 6: Client Stories

Narratives suitable for proposals, case studies, marketing, or training. Uses the SCR (Situation-Complication-Resolution) framework from Barbara Minto's Pyramid Principle.

### Schema

| Field | Type | Description |
|-------|------|-------------|
| title | string | Descriptive story title |
| client | string | Client name or "[Anonymous]" |
| situation | string | Starting state — what was happening before |
| complication | string | What changed, what challenge arose |
| resolution | string | How resolved, outcome achieved |
| story_type | enum | success / challenge / transformation / testimonial |
| usable_in | string[] | proposal / case-study / marketing / training |
| key_quote | string | Direct quote that captures the story |
| metrics | string | Numbers, percentages, timeframes (if available) |
| confidence | number | 0-100 |
| source_speaker | string | Who told the story |
| source_excerpt | string | Verbatim passage containing the story |
| routing | string | vault-stories |

### Signal Phrase Table

| Pattern | Phrases |
|---------|---------|
| Past experience | "Remember when we...", "Last time we...", "Back when we worked with..." |
| Client perspective | "The client said...", "They told us...", "Their feedback was..." |
| Outcome narrative | "We tried X and it...", "After implementing...", "The result was..." |
| Transformation | "Before/after...", "They went from X to Y...", "The turnaround was..." |
| Emotional marker | "They were thrilled...", "It was a nightmare...", "Game-changer..." |
| Metric mention | "[Number]%...", "Saved [time]...", "Increased by..." |

### Story Quality Criteria

Score each component 0-33 (S, C, R each worth 33 points, max 99 + 1 for metrics):

| Component | Present + Specific | Present + Vague | Missing |
|-----------|-------------------|-----------------|---------|
| Situation | +33 | +15 | 0 |
| Complication | +33 | +15 | 0 |
| Resolution | +33 | +15 | 0 |
| Metrics | +1 bonus | — | 0 |

- 80+ = High quality, ready to use
- 50-79 = Usable with enrichment
- <50 = Fragment, save for future completion across meetings

---

## Category 7: Lessons Learned

Institutional knowledge worth preserving — what worked, what didn't, and why.

### Schema

| Field | Type | Description |
|-------|------|-------------|
| lesson | string | Clear statement of what was learned |
| why_it_matters | string | Impact and significance |
| transferable_to | string[] | Other clients, projects, or situations where this applies |
| tags | string[] | Keywords for cross-meeting search |
| confidence | number | 0-100 |
| source_speaker | string | Who shared the lesson |
| source_excerpt | string | Verbatim quote |
| routing | string | vault-lessons |

### Signal Phrase Table

| Pattern | Phrases |
|---------|---------|
| Explicit lesson | "We learned that...", "Turns out...", "The takeaway is..." |
| Retrospective | "Next time we should...", "In hindsight...", "If I could do it over..." |
| Experience-derived | "The mistake was...", "What worked was...", "The key was..." |
| Discovery | "I didn't expect...", "Surprisingly...", "Against my expectation..." |
| Warning | "Watch out for...", "Don't underestimate...", "The trap is..." |

### Double-Loop Learning Check

For each lesson, ask: Does this capture *what* was decided (single-loop) or *why* we decide this way (double-loop)?

- Single-loop: "We should send proposals within 48 hours" (what)
- Double-loop: "Quick turnaround signals competence and urgency — clients who wait >72 hours for proposals are 3x more likely to ghost" (why)

Prefer double-loop lessons — they transfer better across contexts.

---

## Category 8: Consultation Intelligence

Domain-specific discovery/sales intelligence structured around a configurable 5-category consultation framework. Default sub-categories live in `~/.claude/meeting-intelligence/workspace.json` under `consultation_framework.sub_categories`. Extracted from consultation, prospect, and client meetings where discovery questions and needs assessment language are present.

**When to extract:** Meeting type is `consultation`, `prospect`, `client`, or `hiring` AND discovery/needs-assessment language is detected (see signal phrases below). For `hiring` meetings, sub-categories adapt to candidate evaluation — see "Hiring Meeting Adaptation" below.

### Schema

| Field | Type | Description |
|-------|------|-------------|
| content | string | The intelligence captured |
| sub_category | enum | challenges / dream_outcome / current_efforts / bigger_picture / tech_stack |
| tme_classification | enum | time / money / energy (challenges only — omit for other sub-categories) |
| confidence | number | 0-100 point-based score |
| source_speaker | string | Who said it |
| source_excerpt | string | Verbatim transcript quote |
| routing | string | vault-consultation |

### Sub-Category Definitions

#### 1. Primary Challenges (T.M.E.)

Problems the client/prospect faces, classified by Time, Money, or Energy impact.

| T.M.E. | Definition | Example Phrases |
|---------|-----------|----------------|
| **Time** | Delays, bottlenecks, wasted hours, missed deadlines | "We spend hours on...", "It takes forever to...", "We're always behind on..." |
| **Money** | Revenue loss, cost overruns, budget waste, missed opportunities | "We're losing money on...", "It costs us too much to...", "We can't afford to keep..." |
| **Energy** | Burnout, frustration, morale drain, cognitive overload | "It's exhausting to...", "My team is burned out from...", "It's so frustrating that..." |

#### 2. Dream Outcome

The client's ambitious best-case scenario — what success looks like if everything goes right.

| Signal Phrases |
|---------------|
| "In a perfect world...", "Ideally we'd...", "The dream would be...", "If money were no object..." |
| "What I really want is...", "The end goal is...", "Best case scenario..." |
| "I wish we could...", "Imagine if...", "Where I want to be in [timeframe]..." |

#### 3. Current Efforts

What the client is already doing to solve their problems — includes both working and failing approaches.

| Signal Phrases |
|---------------|
| "Right now we're using...", "We've tried...", "Currently we...", "We switched to..." |
| "Our process is...", "We hired someone to...", "We've been doing it manually..." |
| "That didn't work because...", "We gave up on...", "The problem with [current tool] is..." |

#### 4. Bigger Picture / Vision

Strategic context — mission, impact goals, growth plans, market positioning.

| Signal Phrases |
|---------------|
| "Our mission is...", "What drives us is...", "The bigger picture is..." |
| "We're trying to scale...", "In 5 years we want to...", "Our industry is moving toward..." |
| "What sets us apart is...", "We believe in...", "The impact we want to make is..." |

#### 5. Tech Stack

Software, tools, and platforms — how they're used and by whom (leadership, customers, team).

| Signal Phrases |
|---------------|
| "We use [tool] for...", "Our stack is...", "We run on...", "We just switched to..." |
| "Leadership uses...", "The team is on...", "Clients interact through..." |
| "We're looking to replace...", "We outgrew...", "We need something that integrates with..." |

### Confidence Scoring

| Factor | Points | Rationale |
|--------|--------|-----------|
| Explicit statement by client | +30 | Direct expression of need/desire |
| Specific detail (names, numbers, tools) | +25 | Concrete, verifiable |
| Emotional language / emphasis | +15 | Signals importance to speaker |
| Prompted by discovery question | +15 | Structured response, likely accurate |
| Inference from context | -10 | Not directly stated |
| Contradicted elsewhere in meeting | -20 | Inconsistent signal |

### Quality Filter

Consultation intelligence must be:
- **Client-sourced** — From the client/prospect, not the sales team's assumptions
- **Specific** — Names a real problem, tool, or goal (not "things could be better")
- **Categorizable** — Clearly fits one of the 5 sub-categories
- **Actionable** — Informs proposal content, solution design, or follow-up strategy

---

### Hiring Meeting Adaptation

When meeting type is `hiring`, the same 5 sub-categories are extracted but with candidate-evaluation semantics. The processor auto-detects hiring **sub-mode** (Direct vs Agency) from conversation signals.

#### Sub-Mode Detection

| Sub-Mode | Signals |
|----------|---------|
| **Direct** (individual candidate) | "I built...", "My experience...", "In my previous role...", single candidate name, personal portfolio |
| **Agency** (team/company) | "Our team...", "We typically assign...", "Our PM process...", "We've delivered for clients like...", agency/company name, pricing discussion, team composition talk |

#### Sub-Category Mapping

| Standard Sub-Category | Direct Interview | Agency Interview |
|---|---|---|
| challenges → **Gaps/Concerns** | Individual skill gaps, red flags, weak answers | Agency capacity concerns, past project issues, timezone risk, team turnover |
| dream_outcome → **Ideal Profile** | Must-have skills, culture fit criteria | Team composition needs, delivery model, PM style, communication cadence |
| current_efforts → **Background** | Personal portfolio, past roles, hands-on examples | Agency portfolio, client references, team size, years in business |
| bigger_picture → **Goals/Motivation** | Career goals, retention signals, growth trajectory | Agency growth direction, partnership model, long-term availability |
| tech_stack → **Tech Stack** | Individual tools/frameworks, certifications | Agency tech capabilities, infrastructure, DevOps maturity, CI/CD |

#### Agency-Specific Extraction

When sub-mode is `agency`, extract these additional fields alongside the 5 core sub-categories:

| Field | What to Extract |
|-------|----------------|
| **Pricing model** | Fixed bid, hourly, retainer, milestone-based, hybrid T&M+cap. For AI/ML projects: milestone-based or hybrid recommended |
| **Team allocation** | Named team members, seniority mix, dedicated vs shared, replacement guarantee terms |
| **Communication process** | PM tools (Jira/Linear/Slack), standup cadence, weekly sync, timezone overlap hours (minimum 4hr daily recommended) |
| **QA process** | Separate QA function vs self-review, code review process, automated test coverage, staging environments |
| **IP/NDA terms** | Ownership transfer (explicit assignment language, not just "work for hire"), source code in YOUR repo, NDA scope, non-compete |
| **Contract terms** | Warranty period, exit/termination clauses, change management process, payment milestone structure |
| **References** | Specific companies/contacts mentioned, similar project case studies with measurable outcomes |

#### Hiring Signal Phrases

| Category | Direct Interview Signals | Agency Interview Signals |
|----------|------------------------|------------------------|
| Gaps/Concerns | Vague answers, blame-shifting, no concrete metrics | "Yes agency" (agrees to everything), vague portfolio, no named PM |
| Ideal Profile | "I decided to...", specific examples with outcomes | Asks more questions than answers, pushes back on timelines |
| Background | "In my role at...", "I personally built..." | "Our team delivered...", client references, case studies |
| Goals/Motivation | "I want to grow into...", "Long-term I see myself..." | "We're expanding our [capability]...", partnership model talk |
| Tech Stack | "I'm certified in...", "I use [tool] daily" | "Our infrastructure runs on...", CI/CD pipeline description |

#### Red Flags (confidence adjustment: -15 each)

**Direct interview red flags:**
- Vague answers to specific technical probes
- Blame-shifting ("The team didn't...", "Management wouldn't...")
- No concrete metrics ("It went well" with no specifics)
- Can't isolate individual contribution (overuse of "we")
- Badmouthing previous employers

**Agency red flags — sales process:**
- "Yes agency" (agrees to everything without pushback)
- Bait-and-switch team (seniors sell, juniors build)
- Vague portfolio with no specifics
- No named PM assigned
- Dramatically low estimates
- Reluctant to share references
- Delays during sales process

**Agency red flags — contract:**
- No IP transfer clause
- No exit clause
- 100% upfront payment requested
- Pricing without role breakdown
- No warranty period

**Agency red flags — engagement:**
- Missed deadlines without proactive communication
- Demo-ware (features don't actually work)
- Team changes without notice
- Can't access your own repo

#### Green Flags (confidence adjustment: +10 each)

**Direct interview green flags:**
- Specific examples with measurable outcomes
- Ownership language ("I decided to...", "I took initiative...")
- Honest about limitations with learning plan
- Trade-off articulation ("We chose X over Y because...")
- References to mentoring, code review, knowledge sharing

**Agency green flags:**
- Asks more questions than answers
- Pushes back on unrealistic timelines
- Names specific team members
- Shows case studies with measurable outcomes
- Willing to do paid pilot
- Transparent cost breakdown
- Proactive about risks
- Separate QA function
- Provides references unprompted

#### Scoring Framework (0-100)

| Score | Label | Criteria |
|---|---|---|
| 90-100 | Strong Signal | Multiple specific examples, quantified outcomes, deep fluency |
| 70-89 | Clear Signal | Solid examples with specifics, demonstrates competence |
| 50-69 | Moderate Signal | General answers, relevant experience but lacks depth |
| 30-49 | Weak Signal | Vague/inconsistent, surface-level knowledge |
| 10-29 | Concern | Contradictions, avoidance, fundamental misunderstanding |
| 0-9 | Red Flag | Dishonesty indicators, complete misalignment |

**Base score:** 50 (neutral starting point)
**Adjustments:** +10 per concrete quantified example, +10 for honest self-assessment with learning plan, -10 per vague answer to specific probe, -15 for blame-shifting/inconsistency, -20 for inability to explain own past decisions.

#### Agency Evaluation Scorecard (10 dimensions)

For agency interviews, generate a weighted scorecard:

| Dimension | Weight | Score (1-5) |
|-----------|--------|-------------|
| Technical Capability | 20% | |
| Relevant Portfolio | 15% | |
| Communication & PM | 15% | |
| Team Composition | 10% | |
| QA Process | 10% | |
| Pricing Fit | 10% | |
| Cultural Alignment | 5% | |
| Security & IP | 5% | |
| References | 5% | |
| Post-Launch Support | 5% | |

Weighted total provides a comparable score across agency evaluations.

#### Quality Filter (Hiring)

Hiring intelligence must be:
- **Candidate-sourced or interviewer-observed** — not speculation or assumptions
- **Specific** — names a real skill, experience, or concern (not "seemed nice")
- **Categorizable** — fits one of the 5 adapted sub-categories
- **Actionable** — informs hiring decision, follow-up questions, or reference checks
