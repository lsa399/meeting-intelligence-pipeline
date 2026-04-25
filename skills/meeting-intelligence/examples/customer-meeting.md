# Example: Client Meeting Prep (Vault-Powered)

**User Request**: "Prep me for the Halo Foods QBR tomorrow at 2pm with Jane Smith (CTO) and Bob Lee (VP Product)"

---

## Step 1: Accept Input

Extracted from user request:
- **Client**: Halo Foods
- **Meeting type hint**: QBR (quarterly business review)
- **Date**: Tomorrow, 2pm
- **Attendees**: Jane Smith (CTO), Bob Lee (VP Product)

## Step 2: Detect Type & Classify Participants

**Topics DB lookup:**
```
notion-search: { query: "Halo Foods", data_source_url: "collection://{topics_data_source_id}" }
```
Result: Halo Foods — Status: **ACTIVE** → Meeting type: **client**

**Participant classification:**

| Name | Company | Role | Classification |
|------|---------|------|----------------|
| Jane Smith | Halo Foods | CTO | Evaluator / Decision Maker |
| Bob Lee | Halo Foods | VP Product | Influencer |
| Jordan | Your Company | Founder | Team Member |

Template: `reference/client-meeting-template.md`

## Step 3: Query Vault Intelligence

Read `reference/vault-integration.md` → client query strategy → all 6 vault DBs + Meetings + Tasks.

**Parallel vault queries:**

1. **Consultation Notes** (Halo Foods): Found 8 items
   - Challenges: Manual reporting (⏱ Time), integration costs (💰 Money), team fatigue (⚡ Energy)
   - Dream Outcome: "Single dashboard showing all client metrics in real-time"
   - Current Efforts: Using Tableau + manual exports, tried Datadog (too complex)
   - Tech Stack: AWS, React, PostgreSQL, Stripe integration

2. **Objections DB** (Halo Foods): Found 3 items
   - "Timeline feels too aggressive for Phase 2" — Severity: significant — Status: unresolved
   - "Concerned about data migration risk" — Severity: blocking — Status: resolved (POC proved safe)
   - "Price increase from initial proposal" — Severity: minor — Status: deferred

3. **Insights DB** (Halo Foods): Found 5 items
   - Client: "Halo Foods values speed of iteration over feature completeness" — Confidence: 85
   - Technical: "Their API can't handle concurrent batch uploads" — Confidence: 90
   - Product: "They keep asking for mobile dashboard access" — Confidence: 75

4. **Client Stories** (Halo Foods): Found 1 item
   - "Halo Foods Phase 1 Dashboard Launch" — Type: success — Metrics: 60% reduction in manual reporting

5. **Tasks DB** (Halo Foods): Found 4 open tasks
   - "Complete Phase 2 API spec" — Due: next Friday — Status: In progress
   - "Send updated timeline for Q2 milestones" — Due: overdue by 3 days — Status: Not started
   - "Schedule data migration dry run" — Due: next week — Status: Not started

6. **Meetings DB** (Halo Foods): Found 6 prior meetings
   - Last meeting: 3 weeks ago — Monthly check-in — Discussed Phase 2 scope
   - Previous QBR: 3 months ago — Reviewed Phase 1 success, set Phase 2 goals

7. **Lessons Learned**: Found 1 item
   - "POC demos build more trust than slide decks with Halo Foods's technical team"

## Step 4: Search Notion Workspace

```
notion-search: { query: "Halo Foods Phase 2" }
```
Found: Project page, Phase 2 spec, Q1 metrics dashboard

Fetched project page — Phase 2 at 40% completion, 2 milestones upcoming.

## Step 5: Enrich with Research

Claude research:
- QBR best practices: lead with wins, address concerns proactively, end with forward momentum
- Fintech dashboard trends: real-time analytics, mobile-first, embedded analytics growing 30% YoY
- Data migration patterns: blue-green deployment recommended for zero-downtime migration

## Step 6: Generate Internal Pre-Read

```
notion-create-pages: "Halo Foods QBR — Pre-Read (Internal) — [Date]"
```

**Key sections generated:**

### Vault Intelligence

**Relationship Timeline**: 6 meetings over 9 months. Halo Foods has been ACTIVE since Phase 1 launch. Relationship deepening — moved from monthly check-ins to QBR cadence.

**Discovery Profile**: Challenges mapped to T.M.E. framework. Dream outcome clearly stated. Tech stack documented. Current efforts show Tableau fatigue, an opening for what we offer.

**Open Objections**:
| Objection | Severity | Recommended Response |
|-----------|----------|---------------------|
| Timeline too aggressive (Phase 2) | significant | Show updated timeline with buffer. Reference Phase 1 delivery (on time). |
| Price increase concern | minor/deferred | Don't raise unless they do. If asked: frame as scope increase, not price increase. |

**Active Commitments** (ALERT):
- "Send updated timeline" task is **3 days overdue** → Address this proactively in the meeting
- Phase 2 API spec in progress → Demo if ready

### Discussion Strategy
- **Lead with**: Phase 1 success metrics (60% reduction in manual reporting — their words)
- **Address proactively**: The overdue timeline deliverable — apologize and deliver in meeting
- **Avoid**: Don't raise pricing unless they do
- **Ask about**: Mobile dashboard interest (insight says they keep asking — validate timing)

## Step 7: Generate External Agenda

```
notion-create-pages: "Halo Foods — Quarterly Business Review — [Date]"
```

**Generated agenda** (vault-informed but vault-invisible):

1. **Welcome & Q1 Highlights** (5 min) — *Opens with Phase 1 success metrics*
2. **Phase 2 Progress & Timeline** (20 min) — *Proactively addresses timeline concern*
3. **Technical Deep-Dive: Data Migration Approach** (15 min) — *Addresses resolved blocker to reinforce trust*
4. **Product Roadmap & Mobile Access** (10 min) — *Tests mobile dashboard interest from insight*
5. **Open Discussion** (5 min)
6. **Next Steps & Action Items** (5 min)

Note: The agenda naturally addresses the overdue timeline (item 2), probes the mobile interest (item 4), and leads with the win (item 1) — all informed by vault data, but the agenda itself looks like a well-prepared QBR structure.

## Step 8: Create in Notion & Link

```
Meeting prep complete for Halo Foods QBR — [Date]

Created:
- Pre-Read (Internal): [link] — includes vault intelligence, 3 objections tracked, discussion strategy
- Agenda: [link] — 60-min structure, vault-informed topic selection

Meeting type: client | Participants: 3 classified (2 Halo Foods, 1 Your Company)
Vault data: 5 insights, 3 objections, 1 story, 4 open tasks, 8 consultation notes found
Alert: 1 overdue task — "Send updated timeline" (3 days late)
```

---

## Why This Is Better Than Generic Prep

| Aspect | Generic Prep | Vault-Powered Prep |
|--------|-------------|-------------------|
| Objection awareness | None | 3 tracked, responses pre-planned |
| Discovery profile | None | Full T.M.E. framework populated |
| Meeting continuity | None | 6 prior meetings summarized |
| Task awareness | None | Overdue task flagged for proactive address |
| Social proof | None | Success story with their own metrics ready |
| Agenda structure | Template-based | Vault-informed topic selection and ordering |
