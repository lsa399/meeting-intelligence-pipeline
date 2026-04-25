# Client Email Template

Fill-in-the-blanks markdown template for client recap emails. Used by Email mode to draft professional follow-ups from meeting-processor output.

---

## Subject Line Variants

| Meeting Type | Subject Line |
|-------------|-------------|
| `client` | `Following Up: [Meeting Title] — [Date]` |
| `prospect` | `Great Connecting — [Meeting Title] Next Steps` |
| `strategy` | `[Meeting Title] — Key Decisions & Actions` |
| `1on1` | `Our Discussion — Action Items & Next Steps` |
| `internal` | `Meeting Recap: [Meeting Title] — [Date]` |
| `standup` | `[Date] Standup Notes` |

---

## Email Body

```markdown
Hi [Client First Name / Team],

[OPENING — varies by meeting type, see Tone Calibration below]

### Key Takeaways

[TAKEAWAYS — 3-5 bullet points from executive summary + key decisions]
- [Takeaway 1]
- [Takeaway 2]
- [Takeaway 3]

### Our Commitments

[COMMITMENTS — action items where Owner = our team members]
- **[Action]** — [Owner], by [Deadline]
- **[Action]** — [Owner], by [Deadline]

### Your Next Steps

[CLIENT_STEPS — action items where Owner = Client or client team members]
- [Action] — by [Deadline or "at your convenience"]
- [Action] — by [Deadline or "at your convenience"]

### Timeline

[TIMELINE — key dates and milestones extracted from action items and discussion]
- **[Date]**: [Milestone]
- **[Date]**: [Milestone]

[CLOSING — varies by meeting type, see Tone Calibration below]

Best regards,
[Sender Name]
```

---

## Tone Calibration

### Client (warm, partnership-focused)
- **Opening:** "Thank you for taking the time to meet [today/yesterday]. It was a productive discussion, and I wanted to capture what we covered so we stay aligned."
- **Closing:** "Looking forward to continuing our work together. Don't hesitate to reach out if anything comes up before [next milestone/meeting]."

### Prospect (helpful, value-forward)
- **Opening:** "Great connecting with you [today/yesterday]. I really appreciated hearing about [specific challenge or goal mentioned]. Here's a summary of our conversation and next steps."
- **Closing:** "I'm excited about the potential here. I'll have [commitment] over to you by [date]. In the meantime, feel free to reach out with any questions."

### Strategy (concise, action-oriented)
- **Opening:** "Here's a recap of our strategy session — key decisions and action items below."
- **Closing:** "Let's reconvene [timeframe] to check progress on these items."

### 1on1 (personal, supportive)
- **Opening:** "Thanks for the conversation [today/yesterday]. Here's what we discussed and agreed on."
- **Closing:** "Let me know if anything changes or if you need support on any of these items."

---

## Content Rules

- **Include:** Decisions, commitments, next steps, agreed timelines, key takeaways
- **Exclude:** Internal pricing discussions, competitive analysis, internal debates, low-confidence items (< 50), speculative insights
- **Language:** Active voice, specific dates over vague timeframes, "we" language for shared commitments
- **Length:** 200-400 words for client/prospect; 100-200 words for strategy/standup

---

## Internal Traceability Footer

**Not included in the sent email** — appended below a separator for internal reference only:

```markdown
---
<!-- INTERNAL — NOT FOR SENDING -->
Source Meeting: [Meeting Title] — [Date] ([meeting_page_id])
Items Included: [n] commitments, [n] client steps, [n] takeaways
Items Excluded: [n] internal-only, [n] low-confidence, [n] sensitive
Confidence Range: [min]-[max] (avg: [avg]) of included items
Generated: [YYYY-MM-DD] by meeting-reporter Email mode
```
