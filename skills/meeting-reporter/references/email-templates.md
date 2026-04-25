# Email Templates Reference

Extended guidance for Email mode. Covers 4 email variants, content filtering rules, confidence handling, and meeting-type-to-variant mapping.

---

## Email Variants

### 1. Client Recap

**Purpose:** Professional follow-up after a client meeting. Confirms commitments, clarifies next steps.

**Sections:** Opening → Key Takeaways → Our Commitments → Your Next Steps → Timeline → Closing

**Tone:** Warm, partnership-focused. "We" language. Specific over vague.

**Length:** 250-400 words

**Include:** Decisions made, mutual commitments, agreed timelines, key takeaways, next meeting date
**Exclude:** Internal pricing, competitive intel, internal debates, items marked internal-only

---

### 2. Prospect Follow-Up

**Purpose:** Post-discovery or sales meeting follow-up. Reinforces value, moves deal forward.

**Sections:** Opening (reference their challenge) → What We Heard → How We Can Help → Proposed Next Steps → Closing (specific CTA)

**Tone:** Helpful, value-forward. Lead with their problem, not what you sell.

**Length:** 200-350 words

**Include:** Their stated challenges, alignment points, proposed next steps, specific CTA
**Exclude:** Internal qualification notes, pricing unless discussed, competitive comparisons, team assessments

**Special rules:**
- Mirror their language (use their words for their problems)
- Include exactly one clear call-to-action
- Reference a specific moment from the conversation

---

### 3. Internal Summary

**Purpose:** Team-facing recap for stakeholders who weren't in the meeting.

**Sections:** TL;DR (2-3 sentences) → Decisions → Action Items (with owners) → Open Issues → Context for Next Steps

**Tone:** Direct, no fluff. Bullet-heavy.

**Length:** 150-300 words

**Include:** All decisions, all action items, open issues, blockers, internal assessments, confidence scores
**Exclude:** Nothing — internal emails get full transparency

**Special rules:**
- Include confidence scores for uncertain items
- Flag items needing review: "[NEEDS REVIEW] ..."
- Include internal-only insights that were filtered from client-facing versions

---

### 4. Executive Brief

**Purpose:** High-level summary for leadership. Decision-focused, minimal detail.

**Sections:** Bottom Line → Key Decisions → Risks/Blockers → Action Required from Leadership

**Tone:** Concise, decision-oriented. Lead with the conclusion.

**Length:** 100-200 words

**Include:** Decisions, strategic implications, risks, items requiring exec input
**Exclude:** Tactical details, low-priority items, routine tasks, items fully delegated

**Special rules:**
- First sentence = the most important outcome
- Bold any items requiring executive action
- Include client health signal if applicable (positive/neutral/at-risk)

---

### 5. Candidate Follow-Up

**Purpose:** Professional thank-you email to a candidate or agency contact after an interview. Warm, specific, forward-looking.

**Sections:** Opening (thank them for their time) → What Impressed Us (specific, genuine observations) → Next Steps (timeline, process) → Closing (warm, professional)

**Tone:** Warm, specific, professional. Reference a concrete moment from the conversation.

**Length:** 150-250 words

**Include:** Specific things that impressed (reference concrete examples they shared), clear next steps, expected timeline
**Exclude:** Internal assessments, concerns, red flags, salary/rate discussions, comparative notes about other candidates, scoring details

**Special rules:**
- Never include internal evaluation language ("strong candidate", "concerns about...")
- Reference something specific from the conversation (shows you listened)
- Timeline must be concrete ("within the next week" not "soon")
- For agency follow-ups: reference specific team members or case studies they mentioned
- Do NOT send if internal assessment is negative — only generate when explicitly requested

---

## Content Filtering Rules

### Client-Facing Emails (Client Recap, Prospect Follow-Up)

| Category | Include? | Notes |
|----------|----------|-------|
| Action items (our team) | Yes | As "Our Commitments" |
| Action items (client) | Yes | As "Your Next Steps" |
| Key decisions | Yes | Confirmed decisions only |
| Executive summary | Yes | Adapt for audience |
| Internal pricing discussions | **No** | Never in client-facing emails |
| Competitive intelligence | **No** | Never in client-facing emails |
| Internal debates / disagreements | **No** | Present unified position only |
| Low-confidence items (< 50) | **No** | Too uncertain for client communication |
| Speculative insights | **No** | Only confirmed observations |
| Team assessments of client | **No** | Internal use only |
| Client stories (from this meeting) | **No** | Don't feed back their own stories |

### Internal Emails (Internal Summary, Executive Brief)

All content is fair game. Include confidence scores and review flags for uncertain items.

---

## Confidence Filtering for Client-Facing Content

| Confidence | Client-Facing Treatment |
|------------|------------------------|
| 80-100 | Include as stated — firm language: "We will...", "We confirmed..." |
| 50-79 | Include with softer language: "We discussed...", "The plan is to...", "We're targeting..." |
| 20-49 | **Exclude** from client-facing emails |
| < 20 | **Exclude** from all emails |

**Hedging phrases for 50-79 confidence:**
- "As discussed, the current thinking is..."
- "We're working toward..."
- "The tentative plan is..."
- "Pending [condition], we expect to..."

---

## Meeting-Type-to-Variant Mapping

| Meeting Type | Default Variant | Alternative | When to Skip Email |
|-------------|----------------|-------------|-------------------|
| `client` | Client Recap | Internal Summary (for team) | Never — always appropriate |
| `prospect` | Prospect Follow-Up | Internal Summary (for team) | Never — critical for pipeline |
| `internal` | Internal Summary | Executive Brief (if leadership attended) | Skip if standup/routine |
| `standup` | *Skip email* | Internal Summary (if blockers found) | Default skip — too frequent |
| `strategy` | Executive Brief | Internal Summary (for full team) | Skip only if no decisions made |
| `hiring` | *Skip email* | Candidate Follow-Up (if requested) | Default skip — generate internal debrief or candidate thank-you on request |
| `1on1` | *Skip email* | Internal Summary (if action items) | Default skip — personal |

**When the default is "Skip":**
- Don't auto-generate an email
- If user explicitly requests one, use the Alternative variant
- Inform user: "Standup meetings don't usually need email follow-ups. Want me to generate an Internal Summary anyway?"

---

## Traceability Block

Appended to every generated email draft (below separator, not for sending):

```markdown
---
<!-- INTERNAL TRACEABILITY — NOT FOR SENDING -->
Source Meeting: [Title] — [Date] ([meeting_page_id])
Email Variant: [Client Recap | Prospect Follow-Up | Internal Summary | Executive Brief]
Meeting Type: [client | prospect | internal | standup | strategy | 1on1]
Items Included: [n] commitments, [n] client steps, [n] takeaways, [n] decisions
Items Excluded: [n] filtered (reasons: [internal-only: n, low-confidence: n, sensitive: n])
Confidence Range: [min]-[max] of included items (avg: [avg])
Content Filtering: [client-facing | full-transparency]
Generated: [YYYY-MM-DD] by meeting-reporter Email mode
```
