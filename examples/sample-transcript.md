# Sample Meeting Transcript

A short fixture for testing `/meeting-pipeline` end-to-end. Use this when you want to verify the pipeline runs without touching real client data.

**Meeting:** Halo Foods Q1 QBR
**Date:** 2026-04-22
**Type:** client (use as a hint for the processor)
**Duration:** 28 minutes

**Participants:**
- Paula Bryant, VP Operations, Halo Foods (paula@halofoods.com)
- David Park, Director of Engineering, Halo Foods (david@halofoods.com)
- Jordan Chen, Founder, Your Company (jordan@example.com)
- Alex Rivera, Co-founder, Your Company (alex@example.com)

---

**Transcript:**

Jordan: Thanks for making time, Paula. I want to walk through Q1 results, then look at where we go from here.

Paula: Sounds good. I want to flag upfront that we have a deadline pressure on the inventory module. Our finance team needs the Q2 numbers by May 1st, so anything that affects that timeline matters.

Jordan: Understood. Let me start with what's working. The dashboard rollout hit 100% adoption across your operations team. We saw a 30% reduction in the time it takes to close out a shift. That's a real number, audited from your own logs.

David: That tracks with what we're hearing from the floor leads. They actually use it.

Paula: Good. What's next?

Jordan: Two things on the table. First, the inventory module we scoped in February. Second, an idea Alex had around predictive reorder, which I'll let her explain.

Alex: So the reorder concept is: based on the last 18 months of your sales velocity, we can flag SKUs likely to stock out within 14 days. It does not place orders for you. It is a flag, then your buyer decides.

Paula: I like that. But I'm worried about it being yet another tab they have to check. Where does it live?

Alex: Inside the dashboard you already use. Same place you check shift close-outs.

Paula: OK, that works. Keep going.

Jordan: For the inventory module, we're tracking to deliver it by April 29th, three days before your finance deadline. I'll send the updated build plan tonight.

David: One concern. The schema change you mentioned last week. Have you confirmed that won't break our existing reporting?

Jordan: Good catch. Alex, can you handle the schema review and confirm before April 25th?

Alex: I'll do it. I'll loop in Sam from your team for the join validation.

Paula: Sam is in our Slack already. Go ahead.

Jordan: Last item from me: pricing for Q2. I'll send a proposal by Friday. The reorder feature would be a separate line item. I'd rather you see the numbers and decide rather than bundle it.

Paula: Appreciate that. Send it.

Jordan: One more thing. We learned something on the dashboard rollout I want to flag. The hardest part wasn't the technical build. It was getting your floor leads to trust the data. We had to spend two weeks doing daily walk-throughs before they'd rely on it. I want to bake that into how we do the inventory module rollout.

David: That matches what I saw. Good that you're naming it.

Paula: Anything else?

Jordan: That's it. Next steps: build plan tonight, schema review by April 25th, pricing proposal Friday, inventory module April 29th.

Paula: Good. Same time next month?

Jordan: Yes. I'll send a calendar hold.

---

## What this transcript exercises

If you run `/meeting-pipeline "Halo Foods Q1 QBR"` against this fixture, you should see:

- **Action items** with owners (Jordan, Alex), specific deadlines (April 25th, April 29th, Friday)
- **Insights** about adoption (30% reduction in close-out time)
- **Objections** (Paula's concern about another tab; David's concern about schema)
- **Client stories** (the dashboard rollout story with the floor lead trust insight)
- **Lessons learned** (rollout = technical build + trust-building, not just technical)
- **Consultation intelligence** (Q2 pricing decision, predictive reorder feature opportunity)
- **Contacts upserted** for Paula Bryant and David Park

The fixture is intentionally short. Real meetings produce much richer extractions.
