# File Factory Integration Reference

Data handoff pattern for Report mode. meeting-reporter prepares structured content from meeting-processor output, then chains to file-factory for actual document generation. meeting-reporter does NOT generate files directly.

---

## Integration Pattern

```
meeting-processor output
    → meeting-reporter (prepare content, select structure)
        → file-factory (generate PDF/PPTX with theme and formatting)
```

1. **Prepare**: Extract and organize content from meeting-processor output into document sections
2. **Construct prompt**: Build a natural language request for file-factory with all content inline
3. **Chain**: Pass the constructed prompt to file-factory (it triggers on format keywords like "PDF", "PPTX")
4. **Confirm**: Report back to user with file location and summary

---

## PDF Report Structure

### Section Order

| # | Section | Source from Extraction | Notes |
|---|---------|----------------------|-------|
| 1 | Cover Page | Meeting title, date, participants, client | Title + metadata |
| 2 | Executive Summary | Executive summary (3-5 sentences) | Standalone value — someone reads only this |
| 3 | Key Decisions | Decisions extracted from discussion topics | Bulleted, with rationale if available |
| 4 | Action Items | Action items + to-dos table | Table: Owner, Action, Deadline, Priority, Status |
| 5 | Discussion by Topic | Detailed summary, organized by topic | One subsection per topic from structural map |
| 6 | Insights | Insights grouped by category | Category headers, insight + why it matters |
| 7 | Next Steps | Distilled from action items + discussion | Forward-looking, 3-5 items |
| 8 | Appendix | Objections, client stories, lessons learned | Optional — include if present in extraction |

### Content Rules

- Executive Summary: max 200 words, no jargon, standalone value
- Action Items table: sort by priority (H > M > L), then by deadline
- Discussion sections: 100-300 words per topic
- Insights: include confidence level as subtle indicator (not numeric)
- Appendix: only include non-empty categories

---

## PPTX Deck Structure

### Slide Outline (5-8 slides)

| Slide | Title | Content | Layout |
|-------|-------|---------|--------|
| 1 | Title Slide | Meeting title, date, participants | Title layout |
| 2 | Executive Summary | 3-5 key points as bullets | Content layout |
| 3 | Key Decisions | Decision bullets with rationale | Content layout |
| 4 | Action Items | Owner / Action / Deadline table or grouped list | Table layout |
| 5 | Key Insights | Top 3-5 insights with "why it matters" | Two-column layout |
| 6 | Client Stories | If present — situation → outcome format | Content layout |
| 7 | Next Steps | Forward-looking action list | Content layout |
| 8 | Appendix | Supplementary data, metrics, open issues | Content layout |

### Slide Count Rules

- **Minimum 5 slides** (Title, Summary, Decisions, Actions, Next Steps)
- **Maximum 8 slides** — skip optional slides if category is empty
- **Skip Slide 6** (Client Stories) if none extracted
- **Skip Slide 8** (Appendix) if no supplementary data

---

## Meeting-Type Slide Adjustments

| Meeting Type | Include | Skip/Minimize | Special |
|-------------|---------|---------------|---------|
| `client` | All slides, client stories prominent | — | Add "Commitments" slide between Actions and Next Steps |
| `prospect` | Summary, alignment points, next steps | Appendix | Rename "Action Items" → "Proposed Next Steps" |
| `internal` | Decisions, actions, insights | Client stories | Include open issues and blockers |
| `standup` | Actions only (3-slide deck) | Insights, stories, appendix | Minimal deck: Title, Updates, Actions |
| `strategy` | Decisions, insights, next steps | — | Add "Strategic Implications" slide |
| `1on1` | Actions, development goals | Insights, stories | Minimal deck: Title, Discussion, Actions |

---

## File Factory Defaults

When chaining to file-factory, use these defaults unless user specifies otherwise:

| Setting | Default | Notes |
|---------|---------|-------|
| Complexity Level | 4 (Complex) | Information-rich with professional polish |
| Theme | Light | White/light gray backgrounds, dark text |
| Primary Color | `#1F4E79` | Professional navy |
| Accent Color | `#059669` | Professional green |
| Text Color | `#1F2937` | Near-black |
| Font (PDF) | Professional serif/sans-serif | file-factory default |
| Font (PPTX) | Clean sans-serif | file-factory default |

---

## Multi-Document Suite

When generating both PDF and PPTX for the same meeting, apply reading order prefixes:

```
01_[Meeting_Title]_Report.pdf
02_[Meeting_Title]_Highlights.pptx
```

**Reading order logic:**
- PDF report first (comprehensive) → PPTX highlights second (visual summary)
- If adding more documents (e.g., action items spreadsheet), continue numbering: `03_Action_Items.xlsx`

---

## Prompt Templates for File Factory

### PDF Report Prompt

```
Create a professional PDF report for a meeting.

**Title:** [Meeting Title] — Meeting Report
**Date:** [YYYY-MM-DD]
**Participants:** [Participant list]

**Content sections (in order):**

1. **Executive Summary**
[Paste executive summary text]

2. **Key Decisions**
[Paste decisions as bullet points]

3. **Action Items**
[Paste as table: Owner | Action | Deadline | Priority]

4. **Discussion by Topic**
[Paste each topic with its summary]

5. **Insights**
[Paste insights grouped by category]

6. **Next Steps**
[Paste next steps list]

7. **Appendix** (if applicable)
[Paste objections, client stories, lessons learned]

**Settings:** Level 4 complexity, Light theme, professional palette.
**Output:** Save as [filename].pdf
```

### PPTX Highlights Prompt

```
Create a professional presentation deck summarizing a meeting.

**Title:** [Meeting Title] — Meeting Highlights
**Date:** [YYYY-MM-DD]
**Slides (5-8 total):**

Slide 1 — Title
- Title: [Meeting Title]
- Subtitle: [Date] | [Participants]

Slide 2 — Executive Summary
- [3-5 key bullet points]

Slide 3 — Key Decisions
- [Decision bullets]

Slide 4 — Action Items
- [Owner / Action / Deadline grouped list or table]

Slide 5 — Key Insights
- [Top 3-5 insights]

[Slide 6 — Client Stories (if applicable)]
- [Story title: situation → outcome]

Slide [N] — Next Steps
- [Forward-looking items]

**Settings:** Level 4 complexity, Light theme, professional palette.
**Output:** Save as [filename].pptx
```

### Combined Suite Prompt

When generating both documents, run them sequentially:
1. Generate PDF first using the PDF prompt template
2. Generate PPTX second using the PPTX prompt template
3. Apply reading order prefixes: `01_Report.pdf`, `02_Highlights.pptx`
4. Report both files to user with reading order table
