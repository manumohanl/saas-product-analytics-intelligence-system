-- ============================================================
-- Purpose: Create base tables for product event analytics
-- ============================================================

DROP TABLE IF EXISTS fact_events CASCADE;
DROP TABLE IF EXISTS dim_category_tree CASCADE;

CREATE TABLE fact_events (
    event_id BIGSERIAL PRIMARY KEY,
    event_timestamp_ms BIGINT,
    event_datetime TIMESTAMP,
    event_date DATE,
    event_month VARCHAR(20),
    visitor_id BIGINT,
    event_type VARCHAR(50),
    item_id BIGINT,
    transaction_id DOUBLE PRECISION
);

CREATE TABLE dim_category_tree (
    category_id BIGINT PRIMARY KEY,
    parent_id DOUBLE PRECISION
);