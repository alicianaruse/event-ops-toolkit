-- Event attribution example
-- Warehouse-friendly SQL (example)
--
-- Fictional schema and example logic only. This is not connected to a
-- real warehouse and does not use live data.
--
-- What this query answers:
--   For each event, how many people attended, how many signed up,
--   and how many first-time users can reasonably be attributed to
--   that event? From there, cost per attendee and CPA.
--
-- Attribution rule (last-touch, 14-day window):
--   A conversion is attributed to an event if the user attended
--   that event and then converted within 14 days of the event date.
--   If they attended more than one event in that window, credit
--   goes to the most recent attendance before the conversion.
--
-- Why 14 days:
--   Close enough to the event to be a useful read, long enough to
--   catch people who sign up after they are back at their desk.
--   Change the window if the sales cycle is longer.
--
-- A first-time user here is a user whose first conversion falls
-- in that window. Returning users can still be counted as sign-ups
-- if you want program-level activity, but they are excluded from CPA.

-- ---------------------------------------------------------------------------
-- Fictional tables
-- ---------------------------------------------------------------------------
-- dim_event (
--   event_id STRING,
--   event_name STRING,
--   event_date DATE,
--   city STRING,
--   format STRING,
--   budget_usd DECIMAL(12, 2)
-- )
--
-- fct_event_attendance (
--   event_id STRING,
--   user_id STRING,
--   attended_at TIMESTAMP
-- )
--
-- fct_signup (
--   user_id STRING,
--   signed_up_at TIMESTAMP,
--   signup_source STRING
-- )
--
-- fct_conversion (
--   user_id STRING,
--   converted_at TIMESTAMP,
--   is_first_time BOOLEAN,
--   revenue_usd DECIMAL(12, 2)
-- )

-- Attendance is rolled up on its own so later joins do not
-- multiply headcount or revenue.

CREATE OR REPLACE TEMP VIEW event_attendance_rollup AS
SELECT
  event_id,
  COUNT(DISTINCT user_id) AS attendees
FROM fct_event_attendance
GROUP BY event_id
;

-- Sign-ups use the same 14-day window and last-touch rule as
-- conversions, so the two metrics stay comparable. If your signup
-- table is already event-tagged at source, use that flag instead.

CREATE OR REPLACE TEMP VIEW attributed_signups AS
WITH attendance AS (
  SELECT
    a.user_id,
    a.event_id,
    e.event_date,
    a.attended_at
  FROM fct_event_attendance a
  INNER JOIN dim_event e
    ON a.event_id = e.event_id
),

signup_candidates AS (
  SELECT
    s.user_id,
    s.signed_up_at,
    att.event_id,
    att.event_date,
    att.attended_at
  FROM fct_signup s
  INNER JOIN attendance att
    ON s.user_id = att.user_id
   AND DATE(s.signed_up_at) >= att.event_date
   AND DATE(s.signed_up_at) <= att.event_date + INTERVAL 14 DAY
),

ranked AS (
  SELECT
    *,
    row_number() OVER (
      PARTITION BY user_id, signed_up_at
      ORDER BY attended_at DESC, event_date DESC
    ) AS touch_rank
  FROM signup_candidates
)

SELECT
  event_id,
  COUNT(DISTINCT user_id) AS signups
FROM ranked
WHERE touch_rank = 1
GROUP BY event_id
;

CREATE OR REPLACE TEMP VIEW attributed_conversions AS
WITH attendance AS (
  SELECT
    a.user_id,
    a.event_id,
    e.event_name,
    e.event_date,
    a.attended_at
  FROM fct_event_attendance a
  INNER JOIN dim_event e
    ON a.event_id = e.event_id
),

-- Candidate event for each conversion: attended, and converted
-- within 14 days after the event date.
conversion_candidates AS (
  SELECT
    c.user_id,
    c.converted_at,
    c.is_first_time,
    c.revenue_usd,
    att.event_id,
    att.event_name,
    att.event_date,
    att.attended_at,
    DATE(c.converted_at) - att.event_date AS days_to_convert
  FROM fct_conversion c
  INNER JOIN attendance att
    ON c.user_id = att.user_id
   AND DATE(c.converted_at) >= att.event_date
   AND DATE(c.converted_at) <= att.event_date + INTERVAL 14 DAY
),

-- Last-touch: the most recent attendance before the conversion.
ranked AS (
  SELECT
    *,
    row_number() OVER (
      PARTITION BY user_id, converted_at
      ORDER BY attended_at DESC, event_date DESC
    ) AS touch_rank
  FROM conversion_candidates
)

SELECT
  event_id,
  COUNT(DISTINCT CASE WHEN is_first_time THEN user_id END) AS first_time_users,
  ROUND(SUM(revenue_usd), 2) AS attributed_revenue_usd
FROM ranked
WHERE touch_rank = 1
GROUP BY event_id
;

-- ---------------------------------------------------------------------------
-- Event-level rollup
-- Pre-aggregated views are joined on event_id only, so attendance,
-- sign-ups, and revenue are not cross-joined.
-- ---------------------------------------------------------------------------

SELECT
  e.event_id,
  e.event_name,
  e.event_date,
  e.city,
  e.format,
  e.budget_usd,
  COALESCE(att.attendees, 0) AS attendees,
  COALESCE(sig.signups, 0) AS signups,
  COALESCE(conv.first_time_users, 0) AS first_time_users,
  conv.attributed_revenue_usd,

  -- Unit costs: null when the denominator is zero.
  ROUND(e.budget_usd / NULLIF(att.attendees, 0), 2) AS cost_per_attendee_usd,
  ROUND(e.budget_usd / NULLIF(conv.first_time_users, 0), 2) AS cpa_usd,
  ROUND(sig.signups / NULLIF(att.attendees, 0), 4) AS signup_rate,
  ROUND(conv.first_time_users / NULLIF(att.attendees, 0), 4) AS conversion_rate,
  ROUND(
    (conv.attributed_revenue_usd - e.budget_usd) / NULLIF(e.budget_usd, 0),
    4
  ) AS roi

FROM dim_event e
LEFT JOIN event_attendance_rollup att
  ON e.event_id = att.event_id
LEFT JOIN attributed_signups sig
  ON e.event_id = sig.event_id
LEFT JOIN attributed_conversions conv
  ON e.event_id = conv.event_id
ORDER BY e.event_date DESC
;

-- Notes for a data partner:
-- 1. This is last-touch inside a fixed window. First-touch is the same
--    pattern with ORDER BY attended_at ASC in the row_number() window.
-- 2. People who attended but never converted still count as attendees.
-- 3. If a user can have more than one "first-time" flag, fix that in
--    the conversion table rather than in this rollup.
-- 4. Budget is taken from dim_event as a single planned or actual
--    figure. If you track planned vs. actual, join that in here.
-- 5. Date math is written with INTERVAL. Some warehouses use DATEADD
--    or DATE_ADD instead — adjust if your SQL dialect requires it.
