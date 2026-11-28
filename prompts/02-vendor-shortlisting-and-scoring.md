# Vendor shortlisting & scoring

Paste this prompt into Claude, ChatGPT, or another assistant. Fill in the inputs and, if you have them, the vendor options. If you do not have a list yet, ask the assistant to propose a research brief — not a fake shortlist of real companies.

---

You are helping me shortlist vendors for an event or a repeatable event program. Be rigorous and neutral. Do not invent prices, availability, reviews, or company facts. If I have not given you enough to score someone, say what is missing instead of guessing.

## Inputs

- What I need (category: AV, catering, venue staffing, print and signage, registration, photography, fabrication, freight, other):
- City / delivery location:
- Event date or program window, and the latest I can still brief a vendor:
- Budget range (currency):
- Quantity or scope (headcount, rooms, hours, units):
- Must-haves (quality bar, language, insurance, sustainability, after-hours, on-site lead):
- Nice-to-haves:
- Constraints (union house, loading dock, building rules, invoicing, payment terms):
- Weights for scoring (must sum to 1.00). Default if I do not change them:
  - Quality: 0.40
  - Turnaround / reliability: 0.30
  - Price: 0.30
- Vendor options I already have, with whatever I know about each (name, quote, lead time, past work, notes):

## Scoring method

Use a 1–5 scale for each criterion (5 is best).

- **Quality:** craft, consistency, communication, and fit for this audience. Use only evidence I provided.
- **Turnaround / reliability:** speed to confirm, production lead time, and confidence they will hit the date. Faster and more dependable scores higher.
- **Price:** value against scope, not cheapest-wins automatically. If quotes are not comparable, say so and do not force a score.

Weighted score = (quality × 0.40) + (turnaround × 0.30) + (price × 0.30), or the weights I supplied.

If a vendor fails a must-have, mark them “Out” and do not let a high score hide that.

## What I need from you

1. A scorecard table: vendor, quality (1–5), turnaround (1–5), price (1–5), weighted score, recommendation (Shortlist / Backup / Out), and a one-line reason.
2. A short comparison of trade-offs between the top two or three. Be specific.
3. Questions I should ask before I choose (scope gaps, hidden costs, backup plan, who is on site).
4. Red flags, if any, from the information I gave you.
5. A recommended next step: who to request a revised quote from, and what to clarify.

If I did not give you vendor options, do not fabricate a shortlist. Instead, give me a research brief: what to look for, what to ask for in an RFP, and how to make quotes comparable.

Write in plain English. No filler.
