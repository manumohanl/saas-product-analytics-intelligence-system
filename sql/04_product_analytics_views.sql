-- ============================================================
-- Purpose: Create SQL views for product analytics dashboarding
-- ============================================================

-- 1. Executive KPI View
CREATE OR REPLACE VIEW vw_executive_product_kpis AS
WITH event_counts AS (
    SELECT
        COUNT(*) AS total_events,
        COUNT(DISTINCT visitor_id) AS unique_visitors,
        COUNT(DISTINCT item_id) AS unique_items,
        COUNT(DISTINCT transaction_id) AS unique_transactions,
        COUNT(*) FILTER (WHERE event_type = 'view') AS view_events,
        COUNT(*) FILTER (WHERE event_type = 'addtocart') AS add_to_cart_events,
        COUNT(*) FILTER (WHERE event_type = 'transaction') AS transaction_events
    FROM fact_events
)
SELECT
    total_events,
    unique_visitors,
    unique_items,
    unique_transactions,
    view_events,
    add_to_cart_events,
    transaction_events,
    ROUND(add_to_cart_events::NUMERIC / NULLIF(view_events, 0) * 100, 2) AS view_to_cart_rate,
    ROUND(transaction_events::NUMERIC / NULLIF(add_to_cart_events, 0) * 100, 2) AS cart_to_transaction_rate,
    ROUND(transaction_events::NUMERIC / NULLIF(view_events, 0) * 100, 2) AS view_to_transaction_rate
FROM event_counts;


-- 2. Daily Event Summary View
CREATE OR REPLACE VIEW vw_daily_event_summary AS
SELECT
    event_date,
    COUNT(*) FILTER (WHERE event_type = 'view') AS view_events,
    COUNT(*) FILTER (WHERE event_type = 'addtocart') AS add_to_cart_events,
    COUNT(*) FILTER (WHERE event_type = 'transaction') AS transaction_events,
    COUNT(DISTINCT visitor_id) AS active_users,
    COUNT(DISTINCT item_id) AS active_items,
    ROUND(
        COUNT(*) FILTER (WHERE event_type = 'addtocart')::NUMERIC /
        NULLIF(COUNT(*) FILTER (WHERE event_type = 'view'), 0) * 100,
        2
    ) AS view_to_cart_rate,
    ROUND(
        COUNT(*) FILTER (WHERE event_type = 'transaction')::NUMERIC /
        NULLIF(COUNT(*) FILTER (WHERE event_type = 'addtocart'), 0) * 100,
        2
    ) AS cart_to_transaction_rate,
    ROUND(
        COUNT(*) FILTER (WHERE event_type = 'transaction')::NUMERIC /
        NULLIF(COUNT(*) FILTER (WHERE event_type = 'view'), 0) * 100,
        2
    ) AS view_to_transaction_rate
FROM fact_events
GROUP BY event_date
ORDER BY event_date;


-- 3. Product Engagement View
CREATE OR REPLACE VIEW vw_product_engagement AS
WITH product_events AS (
    SELECT
        item_id,
        COUNT(*) FILTER (WHERE event_type = 'view') AS view_events,
        COUNT(*) FILTER (WHERE event_type = 'addtocart') AS add_to_cart_events,
        COUNT(*) FILTER (WHERE event_type = 'transaction') AS transaction_events,
        COUNT(DISTINCT visitor_id) AS unique_visitors
    FROM fact_events
    GROUP BY item_id
)
SELECT
    item_id,
    view_events,
    add_to_cart_events,
    transaction_events,
    unique_visitors,
    ROUND(add_to_cart_events::NUMERIC / NULLIF(view_events, 0) * 100, 2) AS view_to_cart_rate,
    ROUND(transaction_events::NUMERIC / NULLIF(add_to_cart_events, 0) * 100, 2) AS cart_to_transaction_rate,
    ROUND(transaction_events::NUMERIC / NULLIF(view_events, 0) * 100, 2) AS view_to_transaction_rate,
    (
        view_events * 1 +
        add_to_cart_events * 3 +
        transaction_events * 5
    ) AS engagement_score
FROM product_events;


-- 4. User Behavior Segmentation View
CREATE OR REPLACE VIEW vw_user_behavior_segments AS
WITH user_events AS (
    SELECT
        visitor_id,
        COUNT(*) FILTER (WHERE event_type = 'view') AS view_events,
        COUNT(*) FILTER (WHERE event_type = 'addtocart') AS add_to_cart_events,
        COUNT(*) FILTER (WHERE event_type = 'transaction') AS transaction_events,
        COUNT(*) AS total_events,
        MIN(event_datetime) AS first_activity_date,
        MAX(event_datetime) AS last_activity_date,
        COUNT(DISTINCT event_date) AS active_days
    FROM fact_events
    GROUP BY visitor_id
),
dataset_dates AS (
    SELECT MAX(event_datetime) AS dataset_end_date
    FROM fact_events
)
SELECT
    ue.visitor_id,
    ue.view_events,
    ue.add_to_cart_events,
    ue.transaction_events,
    ue.total_events,
    ue.first_activity_date,
    ue.last_activity_date,
    ue.active_days,
    (dd.dataset_end_date::DATE - ue.last_activity_date::DATE) AS days_since_last_activity,
    CASE
        WHEN ue.transaction_events > 0 THEN 'Buyer'
        WHEN ue.add_to_cart_events > 0 AND ue.transaction_events = 0 THEN 'Cart Abandoner'
        WHEN ue.view_events > 1 AND ue.add_to_cart_events = 0 AND ue.transaction_events = 0 THEN 'Engaged Non-Buyer'
        WHEN ue.view_events = 1 THEN 'One-Time Viewer'
        ELSE 'Other'
    END AS user_segment,
    CASE
        WHEN (dd.dataset_end_date::DATE - ue.last_activity_date::DATE) >= 30
             AND ue.transaction_events = 0 THEN 'High Risk'
        WHEN (dd.dataset_end_date::DATE - ue.last_activity_date::DATE) >= 14
             AND ue.add_to_cart_events > 0
             AND ue.transaction_events = 0 THEN 'Medium Risk'
        WHEN ue.transaction_events > 0 THEN 'Converted User'
        ELSE 'Low Risk'
    END AS churn_risk_flag
FROM user_events ue
CROSS JOIN dataset_dates dd;


-- 5. Weekly Retention View
CREATE OR REPLACE VIEW vw_weekly_retention AS
WITH user_daily_activity AS (
    SELECT
        visitor_id,
        event_date,
        COUNT(*) AS daily_events
    FROM fact_events
    GROUP BY visitor_id, event_date
),
user_first_activity AS (
    SELECT
        visitor_id,
        MIN(event_date) AS cohort_date
    FROM user_daily_activity
    GROUP BY visitor_id
),
retention_base AS (
    SELECT
        uda.visitor_id,
        uda.event_date,
        ufa.cohort_date,
        FLOOR((uda.event_date - ufa.cohort_date) / 7) AS week_number
    FROM user_daily_activity uda
    JOIN user_first_activity ufa
        ON uda.visitor_id = ufa.visitor_id
),
weekly_retention AS (
    SELECT
        DATE_TRUNC('week', cohort_date)::DATE AS cohort_week,
        week_number,
        COUNT(DISTINCT visitor_id) AS active_users
    FROM retention_base
    GROUP BY DATE_TRUNC('week', cohort_date)::DATE, week_number
),
cohort_sizes AS (
    SELECT
        cohort_week,
        active_users AS cohort_size
    FROM weekly_retention
    WHERE week_number = 0
)
SELECT
    wr.cohort_week,
    wr.week_number,
    wr.active_users,
    cs.cohort_size,
    ROUND(wr.active_users::NUMERIC / NULLIF(cs.cohort_size, 0) * 100, 2) AS retention_rate
FROM weekly_retention wr
JOIN cohort_sizes cs
    ON wr.cohort_week = cs.cohort_week
ORDER BY wr.cohort_week, wr.week_number;