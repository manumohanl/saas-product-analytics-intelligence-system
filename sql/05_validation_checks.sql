-- ============================================================
-- Purpose: Validate product analytics database quality
-- ============================================================

-- 1. Check total event count
SELECT
    COUNT(*) AS total_events
FROM fact_events;

-- Expected: 2,756,101


-- 2. Check event type distribution
SELECT
    event_type,
    COUNT(*) AS total_events
FROM fact_events
GROUP BY event_type
ORDER BY total_events DESC;

-- Expected:
-- view: 2,664,312
-- addtocart: 69,332
-- transaction: 22,457


-- 3. Check for missing core identifiers
SELECT
    COUNT(*) FILTER (WHERE visitor_id IS NULL) AS missing_visitor_ids,
    COUNT(*) FILTER (WHERE item_id IS NULL) AS missing_item_ids,
    COUNT(*) FILTER (WHERE event_type IS NULL) AS missing_event_types,
    COUNT(*) FILTER (WHERE event_datetime IS NULL) AS missing_event_datetimes
FROM fact_events;


-- 4. Check transaction_id availability by event type
SELECT
    event_type,
    COUNT(*) AS total_events,
    COUNT(transaction_id) AS events_with_transaction_id
FROM fact_events
GROUP BY event_type
ORDER BY total_events DESC;

-- Note:
-- It is normal for view and addtocart events to have missing transaction_id.


-- 5. Check date range
SELECT
    MIN(event_datetime) AS start_datetime,
    MAX(event_datetime) AS end_datetime
FROM fact_events;

-- Expected:
-- 2015-05-03 to 2015-09-18


-- 6. Check unique business entities
SELECT
    COUNT(DISTINCT visitor_id) AS unique_visitors,
    COUNT(DISTINCT item_id) AS unique_items,
    COUNT(DISTINCT transaction_id) AS unique_transactions
FROM fact_events;

-- Expected:
-- unique_visitors: 1,407,580
-- unique_items: 235,061
-- unique_transactions: 17,672


-- 7. Check executive KPI view
SELECT *
FROM vw_executive_product_kpis;


-- 8. Check user segment totals
SELECT
    user_segment,
    COUNT(*) AS total_users
FROM vw_user_behavior_segments
GROUP BY user_segment
ORDER BY total_users DESC;


-- 9. Check churn risk totals
SELECT
    churn_risk_flag,
    COUNT(*) AS total_users
FROM vw_user_behavior_segments
GROUP BY churn_risk_flag
ORDER BY total_users DESC;


-- 10. Check daily summary date coverage
SELECT
    MIN(event_date) AS first_day,
    MAX(event_date) AS last_day,
    COUNT(*) AS total_days
FROM vw_daily_event_summary;


-- 11. Check top products by engagement
SELECT *
FROM vw_product_engagement
ORDER BY engagement_score DESC
LIMIT 20;


-- 12. Check weekly retention output
SELECT *
FROM vw_weekly_retention
LIMIT 20;