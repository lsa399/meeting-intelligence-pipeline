# Pattern Detection

4 cross-meeting analysis algorithms, Pattern DB management, and analysis output format. Patterns surface recurring themes, repeated objections, client trends, and insight clusters from vault data.

---

## When to Run Pattern Detection

### Lightweight (after every Store)

After storing items from a single meeting:
- Run 1-3 extra Notion API calls to check if the newly stored items match existing patterns
- Check only: tag overlap with existing Patterns, exact title/objection similarity
- Budget: 1-3 API calls max (stay within rate limits during Store flow)
- If match found: increment Occurrence Count, update Last Updated
- If new pattern detected at threshold: create Pattern entry

### Full Analysis (Analyze mode only)

User explicitly requests cross-meeting analysis:
- Fetch data from all relevant vault DBs (potentially many API calls)
- Run all 4 algorithms comprehensively
- Generate full analysis report
- Budget: as many API calls as needed (with rate limit delays)

---

## Minimum Data Check

Before running full analysis:
- Query Meetings DB for total count of processed meetings
- **Minimum: 3 meetings** required for meaningful pattern detection
- If fewer: "You have [N] processed meetings. Pattern analysis works best with 3+ meetings. Process more meetings first, then come back for analysis."

---

## Algorithm 1: Recurring Topics

Detect topics that surface across multiple meetings.

### Method

1. **Collect tags**: Query Insights DB and Lessons Learned DB, aggregate all Tags values
2. **Count frequency**: For each unique tag, count how many distinct Meetings it appears in
3. **Threshold**: Tag appears in **3+ meetings** = recurring topic
4. **Rank**: Sort by meeting count (descending), then by total item count

### Lightweight Check (post-Store)

After storing new items:
1. Get tags from newly stored items
2. For each tag, query Patterns DB: filter by Type = `recurring-topic` and title containing the tag
3. If existing pattern found: increment Occurrence Count, add Meeting to Related Meetings, update Last Updated
4. If no pattern but tag appeared in prior items from 2+ other meetings: create new Pattern

### Full Analysis Steps

1. Query all Insights (paginate if needed)
2. Query all Lessons Learned (paginate if needed)
3. Build tag frequency map: `{ tag: { meetings: Set<meeting_id>, count: number } }`
4. Filter to tags meeting threshold (3+ meetings)
5. For each qualifying tag:
   - Check if Pattern already exists (query Patterns DB by title)
   - Update existing or create new Pattern entry
6. Output ranked list

### Output Format

```
### Recurring Topics

| Topic | Meetings | Total Mentions | Trend |
|-------|----------|---------------|-------|
| [tag] | [count] meetings | [N] items | [rising/stable/new] |

Top recurring topic: "[tag]" — appeared in [N] meetings across [date range].
Related insights: [top 2-3 insight titles]
```

---

## Algorithm 2: Recurring Objections

Detect similar objections raised across different meetings or clients.

### Method

1. **Collect objections**: Query Objections DB, get all entries
2. **Semantic grouping**: Group objections by similarity:
   - Same core concern (e.g., "timeline too aggressive" and "deadline unrealistic" = same group)
   - Use title keywords + Context field for matching
   - Group by common objection patterns: price/cost, timeline, trust, scope, technical feasibility, resources, change resistance, competitor
3. **Client spread**: Count distinct clients per group
4. **Threshold**: Same objection type from **3+ meetings OR 2+ clients** = recurring

### Lightweight Check (post-Store)

After storing a new objection:
1. Query Patterns DB: filter by Type = `recurring-objection`
2. Compare new objection title/keywords against existing pattern titles
3. If match: increment Occurrence Count, update Related Meetings
4. If no match but similar objection exists from a different meeting: flag for next full analysis

### Full Analysis Steps

1. Query all Objections (paginate)
2. Group by semantic similarity (keyword overlap in title + context)
3. For each group with 3+ entries or 2+ distinct clients:
   - Check Pattern DB for existing recurring-objection pattern
   - Update or create Pattern entry
4. Calculate resolution rate per group: resolved / total
5. Identify cross-client objections (same concern from different clients = systemic issue)

### Output Format

```
### Recurring Objections

| Objection Theme | Occurrences | Clients | Resolution Rate | Severity |
|----------------|-------------|---------|-----------------|----------|
| [theme] | [count] | [N] clients | [X]% resolved | [most common severity] |

Cross-client objections (systemic issues):
- "[theme]" — raised by [N] different clients. This may indicate a product/process gap.
  Resolution pattern: [how usually resolved]
```

---

## Algorithm 3: Client Trends

Track directional changes per client across time — improvement, deterioration, or stability.

### Method

1. **Scope**: Select a client (or all clients if analyzing portfolio)
2. **Time series**: For each client, query all vault DB entries related to that client, sorted by date
3. **Dimension tracking** across meetings:
   - Sentiment: Are objection severities increasing or decreasing?
   - Engagement: Are more insights/stories being generated (richer meetings)?
   - Concern resolution: What percentage of objections get resolved?
   - Story quality: Are stories getting more complete (higher confidence)?
4. **Directional label**: `improving`, `stable`, `declining`, `new` (too few data points)

### Minimum Data

- **3+ meetings with a client** required for trend analysis
- Fewer: label as `new` and skip trend calculation

### Full Analysis Steps

1. Query Meetings DB filtered by Client text field
2. For each meeting (chronologically):
   - Count objections and their severities
   - Count insights and their confidence levels
   - Count stories and their quality scores
   - Note resolution rates
3. Compare first half vs. second half of meeting history:
   - More resolved objections in recent meetings → `improving`
   - Higher severity objections recently → `declining`
   - Consistent metrics → `stable`
4. Create or update `client-trend` Pattern entry per client

### Output Format

```
### Client Trends

| Client | Meetings | Trend | Key Signal | Since |
|--------|----------|-------|------------|-------|
| [name] | [count] | [improving/stable/declining] | [brief reason] | [first meeting date] |

#### [Client Name] — [Trend]
- **Objection trajectory:** [severity trend over time]
- **Engagement depth:** [insight/story count trend]
- **Resolution rate:** [percentage and trend]
- **Notable shift:** [what changed and when, if applicable]
```

---

## Algorithm 4: Insight Clusters

Group related insights by category + tag overlap to find meta-themes.

### Method

1. **Collect insights**: Query Insights DB with all properties
2. **Cluster criteria**: Two insights are related if they share:
   - Same Category AND at least 1 common Tag, OR
   - 2+ common Tags regardless of category
3. **Form clusters**: Group connected insights (transitive: if A relates to B and B to C, they form one cluster)
4. **Meta-insight synthesis**: For each cluster, generate a higher-level observation that synthesizes the individual insights
5. **Threshold**: Cluster must contain insights from **3+ meetings** to be pattern-worthy

### Full Analysis Steps

1. Query all Insights (paginate)
2. Build adjacency list based on cluster criteria
3. Find connected components (clusters)
4. Filter to clusters spanning 3+ meetings
5. For each qualifying cluster:
   - Identify the dominant category and tags
   - Synthesize a meta-insight statement
   - Create or update `insight-cluster` Pattern entry
6. Rank clusters by size and meeting spread

### Output Format

```
### Insight Clusters

| Cluster Theme | Insights | Meetings | Dominant Category | Key Tags |
|--------------|----------|----------|-------------------|----------|
| [theme] | [count] | [N] meetings | [category] | [top tags] |

#### Cluster: [Theme]
**Meta-insight:** [synthesized higher-level observation]
**Component insights:**
1. [Insight title] — from [meeting, date]
2. [Insight title] — from [meeting, date]
**Implication:** [what this cluster suggests for the business]
```

---

## Pattern Record Management

### Creating a New Pattern

When an algorithm detects a new pattern meeting its threshold:

1. Verify the pattern doesn't already exist: query Patterns DB by Type + Title keywords
2. Create entry with:
   - Title: descriptive, searchable statement
   - Type: matching algorithm type
   - Related Meetings: all meetings where pattern was observed
   - Occurrence Count: initial count
   - Confidence: based on data quality and spread
   - Status: `active`
   - Notes: algorithm output, component items, recommended actions
   - First Seen: today's date
   - Last Updated: today's date

### Updating an Existing Pattern

When new data matches an existing pattern:

1. Increment Occurrence Count
2. Add new Meeting(s) to Related Meetings relation
3. Update Last Updated to today
4. Append new observations to Notes
5. Re-evaluate Confidence if data quality changed

### Status Transitions

| From | To | Trigger |
|------|----|---------|
| `active` | `monitoring` | User marks as acknowledged / no action needed |
| `active` | `resolved` | User confirms the pattern has been addressed |
| `monitoring` | `active` | Occurrence Count increases significantly |
| `resolved` | `active` | Pattern recurs after being marked resolved |

Status transitions are user-initiated. Pattern detection only creates/updates — never changes Status.

### Confidence Criteria for Patterns

| Level | Criteria |
|-------|---------|
| `high` | 5+ occurrences, 3+ clients or meetings, consistent data |
| `medium` | 3-4 occurrences, 2+ clients or meetings |
| `low` | At threshold (3 occurrences), single client, or mixed signals |

---

## Full Analysis Output Format

When running complete Analyze mode, present all findings together:

```
## Cross-Meeting Analysis

**Scope:** [All meetings / Last N meetings / Client X meetings]
**Data:** [N] meetings, [N] vault entries analyzed
**Date range:** [earliest] to [latest]

### Summary
[2-3 sentence overview of key findings]

### Patterns Ranked by Significance

1. **[Pattern title]** ([type], [confidence])
   - [Key detail]
   - Recommended action: [suggestion]

2. **[Pattern title]** ...

### Meta-Observations
- [Higher-level synthesis across all pattern types]
- [Business implications]
- [Blind spots or gaps in the data]

### Recommended Actions
1. [Most impactful action based on patterns]
2. [Second priority]
3. [Third priority]

### Data Quality Notes
- [Any gaps, low-confidence items, or incomplete data]
- [Suggestions for improving future analysis]
```
