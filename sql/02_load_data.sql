-- ============================================================
-- Purpose: Load cleaned CSV files into PostgreSQL
-- ============================================================

COPY fact_events (
    event_timestamp_ms,
    event_datetime,
    event_date,
    event_month,
    visitor_id,
    event_type,
    item_id,
    transaction_id
)
FROM 'C:\Users\lmanu\OneDrive\Desktop\Project 3 SaaS Product Analytics Intelligence System\data\processed\events_clean.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE
);

COPY dim_category_tree (
    category_id,
    parent_id
)
FROM 'C:\Users\lmanu\OneDrive\Desktop\Project 3 SaaS Product Analytics Intelligence System\data\processed\category_tree_clean.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE
);