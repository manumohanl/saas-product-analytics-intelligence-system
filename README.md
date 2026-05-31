# SaaS Product Analytics Intelligence System

## Project Overview

This project is a **SaaS/Product Analytics Intelligence System** built to analyze user behavior, product engagement, funnel performance, retention, and churn-risk patterns from event-level ecommerce data.

The project simulates how a product analytics team would monitor user activity across the customer journey:

**Product View → Add to Cart → Purchase**

The final deliverable is a multi-page **Power BI dashboard** powered by **PostgreSQL SQL views**, with supporting Python-based data exploration and preparation.

---

## Business Problem

Product and growth teams need to understand how users interact with products, where users drop off in the funnel, which products drive engagement, and which users are at risk of becoming inactive.

This project answers key business questions such as:

* How many users are interacting with the product?
* Where is the largest funnel drop-off happening?
* Which products receive the most engagement and purchases?
* Are users returning after their first activity?
* Which users are buyers, cart abandoners, engaged non-buyers, or one-time viewers?
* Which users are at high inactivity/churn risk?

---

## Dataset

The project uses the **RetailRocket Recommender System Dataset**, which contains real-world ecommerce behavior data.

Main files used:

* `events.csv`
* `category_tree.csv`

The main event dataset contains:

* Product views
* Add-to-cart events
* Transaction events
* Visitor IDs
* Item IDs
* Event timestamps
* Transaction IDs

Dataset summary:

| Metric              |                    Value |
| ------------------- | -----------------------: |
| Total Events        |                2,756,101 |
| Unique Visitors     |                1,407,580 |
| Unique Items        |                  235,061 |
| Unique Transactions |                   17,672 |
| Date Range          | 2015-05-03 to 2015-09-18 |

Event distribution:

| Event Type  |     Count |
| ----------- | --------: |
| View        | 2,664,312 |
| Add to Cart |    69,332 |
| Transaction |    22,457 |

---

## Tools Used

| Tool       | Purpose                                                          |
| ---------- | ---------------------------------------------------------------- |
| Python     | Data exploration, cleaning, feature preparation, CSV exports     |
| Pandas     | Data manipulation and summary table creation                     |
| PostgreSQL | SQL database, analytics modeling, and SQL views                  |
| SQL        | KPI calculations, funnel analysis, segmentation, retention views |
| Power BI   | Dashboard creation and visual analytics                          |
| DAX        | KPI measures and dashboard calculations                          |
| VS Code    | Development environment                                          |
| pgAdmin    | PostgreSQL database management                                   |
| GitHub     | Project documentation and portfolio publishing                   |

---

## Project Architecture

```
RetailRocket Dataset
        ↓
Python Notebook Exploration
        ↓
Cleaned Event Tables
        ↓
PostgreSQL Database
        ↓
SQL Views for Analytics
        ↓
Power BI Dashboard
        ↓
GitHub Documentation + Screenshots
```

The project follows a realistic analytics workflow:

1. Load raw event-level data.
2. Explore event types, users, products, and timestamps.
3. Create cleaned datasets for SQL loading.
4. Load processed data into PostgreSQL.
5. Build SQL views for product analytics.
6. Connect Power BI to PostgreSQL views.
7. Build a multi-page product analytics dashboard.
8. Document insights and project workflow.

---

## Folder Structure

```
Project 3 SaaS Product Analytics Intelligence System/
│
├── data/
│   ├── raw/
│   ├── staging/
│   ├── processed/
│   ├── sql_exports/
│   └── powerbi_exports/
│
├── notebooks/
│   └── 01_data_exploration.ipynb
│
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_load_data.sql
│   ├── 03_clean_transform.sql
│   ├── 04_product_analytics_views.sql
│   └── 05_validation_checks.sql
│
├── scripts/
│   ├── clean_events.py
│   ├── prepare_sql_load_files.py
│   └── generate_synthetic_events.py
│
├── dashboard/
│
├── reports/
│   └── screenshots/
│
├── docs/
│
├── README.md
├── requirements.txt
└── .gitignore
```

Note: Raw data, processed data, Power BI files, virtual environments, and environment files are excluded from GitHub using `.gitignore`.

---

## Data Processing

Python was used for initial exploration and preparation of the event-level data.

Main processing steps included:

* Loaded raw CSV files.
* Checked dataset shape, columns, data types, and missing values.
* Converted millisecond timestamps into readable datetime fields.
* Created event date and event month fields.
* Built event-level, product-level, user-level, and retention summary tables.
* Exported cleaned files for PostgreSQL loading and Power BI validation.

Key generated fields:

* `event_datetime`
* `event_date`
* `event_month`
* `user_segment`
* `churn_risk_flag`
* `days_since_last_activity`
* `engagement_score`
* `retention_rate`

---

## PostgreSQL Database Design

Database name:

```
product_analytics_intelligence
```

Main SQL tables:

| Table               | Purpose                            |
| ------------------- | ---------------------------------- |
| `fact_events`       | Main event-level fact table        |
| `dim_category_tree` | Category hierarchy reference table |

Main SQL views:

| SQL View                    | Purpose                                                     |
| --------------------------- | ----------------------------------------------------------- |
| `vw_executive_product_kpis` | Overall product KPI summary                                 |
| `vw_daily_event_summary`    | Daily events, active users, and conversion rates            |
| `vw_product_engagement`     | Product-level views, carts, purchases, and engagement score |
| `vw_user_behavior_segments` | User segmentation and churn-risk classification             |
| `vw_weekly_retention`       | Weekly cohort retention analysis                            |

---

## SQL Features Used

This project uses SQL for realistic SaaS/product analytics modeling.

SQL techniques included:

* Table creation
* CSV loading with `COPY`
* Aggregations
* `COUNT DISTINCT`
* Filtered aggregation using `FILTER`
* Common Table Expressions
* Date calculations
* User segmentation with `CASE`
* Churn-risk classification
* Cohort retention logic
* Weekly retention calculations
* SQL views for Power BI reporting
* Data validation checks

Example business logic implemented in SQL:

```sql
CASE
    WHEN transaction_events > 0 THEN 'Buyer'
    WHEN add_to_cart_events > 0 AND transaction_events = 0 THEN 'Cart Abandoner'
    WHEN view_events > 1 AND add_to_cart_events = 0 AND transaction_events = 0 THEN 'Engaged Non-Buyer'
    WHEN view_events = 1 THEN 'One-Time Viewer'
    ELSE 'Other'
END AS user_segment
```

---

## Dashboard Overview

The final Power BI dashboard contains 5 pages:

1. **Executive Overview**
2. **Funnel Analysis**
3. **Product Engagement**
4. **Retention and Cohorts**
5. **User Segments and Churn Risk**

Navigation buttons were added to improve dashboard usability and create a more polished report experience.

---

## Dashboard Page 1: Executive Overview

This page provides a high-level summary of product performance.

Key visuals:

* Total Events
* Unique Visitors
* Unique Items
* View-to-Cart Rate
* Cart-to-Purchase Rate
* Conversion Rate
* Daily Active Users Trend
* Daily Transaction Events
* User Segment Distribution
* Churn Risk Distribution

Screenshot:

![Executive Overview](reports/screenshots/01_executive_overview.png)

---

## Dashboard Page 2: Funnel Analysis

This page analyzes the product funnel:

```
View → Add to Cart → Purchase
```

Key visuals:

* View Events
* Add-to-Cart Events
* Purchase Events
* View-to-Cart Rate
* Cart-to-Purchase Rate
* Overall Conversion Rate
* Funnel Stage Volume
* Daily Conversion Rates

Main insight:

The largest drop-off occurs between product views and add-to-cart actions. Users who add items to cart convert at a much stronger rate than the overall visitor base.

Screenshot:

![Funnel Analysis](reports/screenshots/02_funnel_analysis.png)

---

## Dashboard Page 3: Product Engagement

This page identifies top-performing products by engagement, views, carts, and purchases.

Key visuals:

* Active Items
* Total Views
* Total Carts
* Total Purchases
* Top Products by Engagement Score
* Top Products by Purchases
* Product Views vs Purchases

Engagement score logic:

```
Engagement Score = Views + (Add to Cart Events × 3) + (Transaction Events × 5)
```

Main insight:

Some products generate high views but relatively low purchases, while a smaller set of products show stronger purchase performance and higher engagement quality.

Screenshot:

![Product Engagement](reports/screenshots/03_product_engagement.png)

---

## Dashboard Page 4: Retention and Cohorts

This page analyzes weekly retention and repeat engagement behavior.

Key visuals:

* Total Cohorts
* Average Week 1 Retention
* Average Week 4 Retention
* Weekly Retention Trend
* Cohort Size by Week
* Average Retention by Week Number

Main insight:

Retention drops sharply after the first week. Most users do not return consistently after their first activity period, indicating a major opportunity for activation and re-engagement strategies.

Screenshot:

![Retention and Cohorts](reports/screenshots/04_retention_and_cohorts.png)

---

## Dashboard Page 5: User Segments and Churn Risk

This page breaks users into behavioral segments and inactivity-risk groups.

User segments:

* Buyer
* Cart Abandoner
* Engaged Non-Buyer
* One-Time Viewer

Churn-risk categories:

* High Risk
* Medium Risk
* Low Risk
* Converted User

Key visuals:

* Total Users
* Buyers
* Cart Abandoners
* High Risk Users
* User Segment Distribution
* Churn Risk Distribution
* User Segment by Churn Risk Matrix

Main insight:

Most users are one-time viewers, and a large share of users are classified as high-risk inactive users. This suggests the product has strong traffic volume but weak repeat engagement and conversion depth.

Screenshot:

![User Segments and Churn Risk](reports/screenshots/05_user_segments_churn_risk.png)

---

## Key Insights

### 1. Major funnel drop-off occurs before cart activity

The product receives a high number of views, but only a small percentage of users add items to cart.

| Funnel Metric           |  Value |
| ----------------------- | -----: |
| View-to-Cart Rate       |  2.60% |
| Cart-to-Purchase Rate   | 32.39% |
| Overall Conversion Rate |  0.84% |

This indicates that product-page engagement and cart initiation are the biggest areas for improvement.

---

### 2. Cart users show much stronger purchase intent

Although only a small number of users add items to cart, users who do add to cart convert at a much stronger rate.

This suggests that improving product discovery, product detail pages, recommendations, or promotions could increase cart activity and improve overall conversion.

---

### 3. Retention is weak after the first activity week

Average retention drops quickly after Week 1 and continues declining over later weeks.

This suggests that most users interact once but do not return consistently.

Potential business actions:

* Personalized remarketing
* Email/push re-engagement
* Improved onboarding
* Better product recommendations
* Cart abandonment campaigns

---

### 4. Most users are one-time viewers

User segment distribution shows that a large share of users only view once and do not progress further.

| Segment           |   Users |
| ----------------- | ------: |
| One-Time Viewer   | 998,953 |
| Engaged Non-Buyer | 369,762 |
| Cart Abandoner    |  27,146 |
| Buyer             |  11,719 |

This highlights an activation problem: many users enter the platform but do not engage deeply.

---

### 5. High-risk inactive users dominate the user base

Churn-risk analysis shows that a large share of non-converted users have not returned recently within the dataset window.

| Churn Risk Category |     Users |
| ------------------- | --------: |
| High Risk           | 1,100,317 |
| Low Risk            |   292,218 |
| Converted User      |    11,719 |
| Medium Risk         |     3,326 |

This churn-risk flag is an inactivity-risk proxy based on the final date in the dataset.

---

## Data Validation

Validation checks were performed in PostgreSQL to confirm data quality and consistency.

Checks included:

* Total event count
* Event type distribution
* Missing visitor IDs
* Missing item IDs
* Missing event types
* Missing event timestamps
* Unique visitors
* Unique items
* Unique transactions
* Date range validation
* User segment totals
* Churn-risk totals
* Retention output validation

Core validation result:

| Check                   | Result |
| ----------------------- | -----: |
| Missing Visitor IDs     |      0 |
| Missing Item IDs        |      0 |
| Missing Event Types     |      0 |
| Missing Event Datetimes |      0 |

---

## How to Run This Project

### 1. Clone the repository

```bash
git clone <your-repository-url>
cd "Project 3 SaaS Product Analytics Intelligence System"
```

### 2. Create a virtual environment

```bash
python -m venv venv
```

Activate it on Windows:

```bash
venv\Scripts\activate
```

### 3. Install dependencies

```bash
pip install -r requirements.txt
```

### 4. Download the dataset

Download the RetailRocket Recommender System Dataset from Kaggle and place the raw CSV files inside:

```
data/raw/
```

Expected raw files:

```
events.csv
item_properties_part1.csv
item_properties_part2.csv
category_tree.csv
```

### 5. Run the notebook

Open and run:

```
notebooks/01_data_exploration.ipynb
```

This notebook creates cleaned files and exported summary tables.

### 6. Create PostgreSQL database

Create a PostgreSQL database named:

```
product_analytics_intelligence
```

### 7. Run SQL scripts

Run the SQL scripts in order:

```
sql/01_create_tables.sql
sql/02_load_data.sql
sql/03_clean_transform.sql
sql/04_product_analytics_views.sql
sql/05_validation_checks.sql
```

### 8. Connect Power BI

In Power BI Desktop:

```
Home → Get Data → PostgreSQL Database
```

Use:

```
Server: localhost:5433
Database: product_analytics_intelligence
```

Load the following views:

```
vw_executive_product_kpis
vw_daily_event_summary
vw_product_engagement
vw_user_behavior_segments
vw_weekly_retention
```

---

## Power BI Report File

The `.pbix` file is excluded from GitHub using `.gitignore` because Power BI files can be large.

Dashboard screenshots are included in:

```
reports/screenshots/
```

---

## Limitations

* The dataset is historical and does not refresh live.
* Churn-risk is based on inactivity within the dataset window, not true subscription churn.
* The funnel is event-based, not session-based.
* Product names are not available, so product analysis uses `item_id`.
* Revenue is not included in the dataset, so the project focuses on behavioral product analytics rather than financial analytics.

---

## Future Improvements

Possible future improvements:

* Add session-level funnel logic.
* Add product category enrichment.
* Add revenue simulation.
* Add synthetic daily event generation for automation.
* Build a Streamlit app for product analytics exploration.
* Add machine learning-based churn prediction.
* Add recommendation performance analysis.
* Add automated refresh pipeline.
* Add SQL materialized views for performance optimization.

---

## Project Summary

This project demonstrates how event-level product data can be transformed into a full product analytics intelligence system using Python, PostgreSQL, SQL, and Power BI.

It showcases practical analytics skills for SaaS/Product Analyst and Data Analyst roles, including:

* Product funnel analysis
* Conversion rate analysis
* Product engagement scoring
* User segmentation
* Churn-risk classification
* Cohort retention analysis
* SQL view development
* Power BI dashboard design
* Business insight communication

The final dashboard helps product and growth teams identify where users drop off, which products perform best, how users return over time, and which user groups need re-engagement.
