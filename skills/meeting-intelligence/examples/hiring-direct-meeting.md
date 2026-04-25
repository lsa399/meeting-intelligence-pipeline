# Example: Direct Candidate Interview Prep

**User Request**: "Get me ready for the technical interview with Sarah Chen tomorrow — she's the React developer candidate"

---

## Step 1: Accept Input

Extracted from user request:
- **Candidate**: Sarah Chen
- **Role**: React developer
- **Meeting type hint**: Technical interview
- **Date**: Tomorrow

## Step 2: Detect Type & Classify Participants

**Topics DB lookup:**
```
notion-search: { query: "Sarah Chen", data_source_url: "collection://{topics_data_source_id}" }
```
Result: Sarah Chen — found under Hiring area → Meeting type: **hiring-direct**

**Title keyword confirmation**: "technical interview" matches hiring-direct signals.

Template: `reference/hiring-direct-template.md`

## Step 3: Query Vault Intelligence

**Vault queries:**

1. **Consultation Notes** (Sarah Chen): Found 4 items from phone screen
   - Background: 3 years at fintech startup, led migration from Angular to React
   - Tech Stack: React, TypeScript, Node.js, "very comfortable" with GraphQL
   - Gaps/Concerns: No experience with Next.js (our primary framework) — Confidence: 65
   - Goals/Motivation: "Wants to work on product, not just implement designs" — Confidence: 80

2. **Meetings DB**: Found 1 prior meeting
   - Phone screen (2 weeks ago) — Interviewer: Jordan — Signal: Clear (72/100)
   - Key takeaway: "Strong React fundamentals, articulate about architecture decisions, needs Next.js ramp-up assessment"

3. **Insights DB** (team/technical): Found 2 items
   - Team: "We're stretched thin on frontend work" — Confidence: 85
   - Technical: "Next.js App Router migration is our biggest frontend initiative this quarter"

4. **Tasks DB**: Found 1 item
   - "Send Sarah Chen technical assessment link" — Status: Completed

## Step 4: Search Notion Workspace

```
notion-search: { query: "React developer hiring" }
```
Found: Job spec page, hiring pipeline board.

Fetched job spec — Key requirements: React/TypeScript, Next.js preferred, API integration experience, component library contribution.

## Step 5: Enrich with Research

Claude research:
- Angular-to-React migration is a strong signal — shows framework evaluation skills
- GraphQL + React combo is increasingly standard in fintech
- Key Next.js assessment topics: App Router vs Pages Router, Server Components, data fetching patterns

## Step 6: Generate Internal Pre-Read

```
notion-create-pages: "Sarah Chen Technical Interview — Pre-Read (Internal) — [Date]"
```

**Key sections:**

### Candidate Assessment History

**Background**: 3 years at fintech startup. Led Angular→React migration (team of 4). Comfortable with React, TypeScript, Node.js, GraphQL.

**Prior Round Score**: 72/100 (Clear Signal)
- Strong: Architecture articulation, React fundamentals, migration experience
- Probe deeper: Next.js specifically, Server Components understanding, testing approach

**Gaps/Concerns**:
| Concern | Severity | Probe Strategy |
|---------|----------|---------------|
| No Next.js experience | Medium | Ask about Server Components concepts, SSR understanding, willingness to learn |
| "Wants product work" — verify alignment | Low | Discuss our product process, where frontend devs influence product |

**Green flags from phone screen**:
- Ownership language: "I decided to..." when describing migration
- Specific metrics: "Reduced bundle size by 40% during migration"
- Honest about limitations: Acknowledged Next.js gap proactively

### Team Needs Context
- Frontend team is stretched thin (from Insights DB)
- Next.js App Router migration is the biggest frontend initiative
- Need someone who can contribute to component library

### Recommended Probing Questions

**Must-Ask (from gaps):**
1. "Walk me through how you'd approach learning Next.js App Router. What's your mental model for Server Components vs Client Components?"
2. "Describe a time you had to ramp up on a new framework quickly. What was your strategy?"

**Technical Assessment:**
1. "In your Angular→React migration, how did you handle state management? What patterns did you evaluate?"
2. "Show me how you'd design a data fetching pattern for a dashboard with 5 independent data sources" (tests: React Query/SWR awareness, loading states, error boundaries)
3. "How do you approach component API design when building for a shared component library?"

**Product Alignment:**
1. "Tell me about a time you pushed back on a design or product decision. What happened?"
2. "How do you balance shipping fast vs. building the right thing?"

### Scoring Checklist
- [ ] Specific examples with measurable outcomes
- [ ] Honest about Next.js gap + concrete learning plan
- [ ] Can articulate trade-offs (chose X over Y because...)
- [ ] Shows interest in product influence, not just execution

## Step 7: Generate External Agenda

```
notion-create-pages: "Technical Interview: React Developer — [Date]"
```

**Generated agenda:**

1. **Introductions** (5 min) — Meet the team
2. **Architecture & Experience Discussion** (20 min) — Previous projects, migration experience, technical decisions
3. **Technical Problem-Solving** (20 min) — Component design and data fetching patterns
4. **Product & Collaboration** (10 min) — Working style, product influence, team dynamics
5. **Your Questions** (10 min) — Anything about the role, team, or company

**Preparation note to candidate**: "Come prepared to discuss specific projects where you made architectural decisions. We'll do some collaborative problem-solving — no gotcha questions."

## Step 8: Create in Notion & Link

```
Meeting prep complete for Sarah Chen Technical Interview — [Date]

Created:
- Pre-Read (Internal): [link] — includes prior round assessment, 2 gaps to probe, team context
- Agenda: [link] — 65-min structure, calibrated to prior round findings

Meeting type: hiring-direct | Round: Technical (Round 2)
Vault data: 4 consultation notes, 1 prior interview, 2 team insights found
Prior round signal: Clear (72/100) — focus this round on Next.js gap and product alignment
```
