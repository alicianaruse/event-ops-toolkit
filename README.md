# Event Ops Toolkit

A small set of tools I use to plan events, shortlist vendors, and report on what actually converted.

I run large-scale community, VIP, and partner events. I work closely with BD and data teams, and I'm data-driven about what actually converts. These are the reusable pieces: AI prompt templates for briefing and reporting, a vendor scorecard, a post-event metrics sheet, a simple ROI calculator, and an example SQL query for event attribution.

Nothing here is from a live program. The numbers in the templates and calculator are fictional examples.

## What's inside

- **[prompts/](prompts/)** — four prompts I drop into an AI assistant when I'm briefing an event, scoring vendors, writing a post-event report, or drafting partner outreach.
- **[templates/](templates/)** — a vendor scorecard and a post-event metrics CSV, with clearly labeled `EXAMPLE` rows.
- **[calculator/](calculator/)** — a static event ROI calculator. Open [`calculator/index.html`](calculator/index.html) in a browser, or use GitHub Pages once this repo is published (`/calculator/`).
- **[sql/](sql/)** — one example, warehouse-friendly SQL query for attributing first-time users to an event, on a fictional schema.

## Event ROI calculator

![Event ROI calculator showing fictional example figures](docs/calculator.png)

Enter the event budget, attendance, sign-ups, and first-time users. Add attributed revenue if you have it. The page updates as you type and shows cost per attendee, cost per sign-up, CPA, conversion rates, and ROI.

The formulas are also on the page. CPA is `budget ÷ first-time users`. ROI is `(revenue − budget) ÷ budget`, and only appears when revenue is provided.

## How to use the prompts and templates

Each prompt is a Markdown file with a short "how to use" note at the top. Paste it into Claude, ChatGPT, or any other assistant, then fill in the inputs. The prompts are written so the assistant asks when something is missing, rather than inventing it.

Open the CSVs in a spreadsheet. Replace the `EXAMPLE` rows with your own vendors and events. The scorecard uses weighted quality, turnaround, and price (0.40 / 0.30 / 0.30 by default). Change the weights if your priorities are different. A must-have failure should still mark a vendor "Out," even if the weighted score looks strong — there is an example of that in the file.

`signup_rate` and `conversion_rate` in the metrics sheet are decimals (`0.45` = 45%). `roi_pct` is a percent (`133` = 133%), and is left blank when revenue was not recorded.

## SQL example

[`sql/event-attribution-example.sql`](sql/event-attribution-example.sql) is a commented, warehouse-friendly example. It assumes a fictional set of tables and a 14-day last-touch attribution window. It is not connected to any real warehouse. Date functions may need a small tweak depending on the SQL dialect.

## Why this is public

I work in events, growth, and operations, and I care about vendor quality, turnaround, pricing, and reporting — not activity for its own sake. This repo is a small, honest look at how I think about that work, including the AI workflows I use to brief events and shortlist vendors.

## License

MIT © Alicia Naruse 2026
