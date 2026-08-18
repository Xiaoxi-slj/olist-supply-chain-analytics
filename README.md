# Olist Supply Chain Delivery Performance Analytics

An end-to-end supply chain analytics project using PostgreSQL, SQL, and Power BI to measure e-commerce fulfillment reliability, delivery speed, cancellation risk, freight efficiency, geographic variation, category performance, and seller dispatch performance.

## Business Objective

The project answers four operational questions:

1. Are customer orders arriving on or before the promised delivery date?
2. How long does end-to-end delivery take, and how does performance change over time?
3. Which customer regions, product categories, and sellers require operational attention?
4. How large is freight cost relative to delivered product sales?

## Dataset

The project uses the [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), an anonymized commercial dataset containing approximately 100,000 orders placed in Brazil between 2016 and 2018.

Six source files are used:

| Source table | Rows | Grain |
|---|---:|---|
| `orders` | 99,441 | One row per order |
| `order_items` | 112,650 | One row per order item |
| `customers` | 99,441 | One row per customer record |
| `sellers` | 3,095 | One row per seller |
| `products` | 32,951 | One row per product |
| `category_translation` | 71 | One row per category translation |

Raw CSV files are not committed to this repository; the download script retrieves the six required files from Olist's public data repository.

## Tools

- PostgreSQL and pgAdmin for data storage, validation, modeling, and SQL analysis
- Power BI Desktop for the two-page interactive dashboard
- DAX for filter-responsive KPI calculations
- GitHub for documentation and reproducibility

## KPI Definitions

| KPI | Result | Definition | Eligibility rule |
|---|---:|---|---|
| Total Orders | 99,441 | Distinct order count | All orders |
| On-time Delivery Rate | 91.89% | Orders delivered on or before the estimated delivery date / eligible delivered orders | Status is `delivered`; actual and estimated delivery dates are present |
| Average Delivery Lead Time | 12.56 days | Average number of days from order purchase to customer delivery | Status is `delivered`; purchase and actual delivery dates are present |
| Cancellation Rate | 0.63% | Canceled orders / all orders | Status value `canceled` is used |
| Freight-to-Sales Ratio | 16.66% | Total freight value / total product sales value | Delivered order items only |

Seller ranking uses **Dispatch On-time Rate**, defined as the percentage of eligible seller-orders handed to the carrier on or before every applicable item shipping-limit date. This metric is more seller-controllable than final-mile delivery.

## Data Quality Summary

- No duplicate `order_id`, `(order_id, order_item_id)`, `customer_id`, seller key, or product key was found.
- Delivery timestamps are structurally missing for canceled, unavailable, shipped, and other incomplete lifecycle states; these records are not automatically deleted or imputed.
- Eight orders marked `delivered` have no customer delivery timestamp and are excluded from delivery KPIs.
- Twenty-three records show customer delivery before carrier handoff. Another 1,359 show carrier handoff before approval. The original values remain unchanged and are documented as timestamp-sequence anomalies.
- Referential-integrity checks are included for the order, customer, product, and seller joins.

## Data Model

```mermaid
erDiagram
    CUSTOMERS ||--|| ORDERS : places
    ORDERS ||--o{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : identifies
    SELLERS ||--o{ ORDER_ITEMS : fulfills
    CATEGORY_TRANSLATION ||--o{ PRODUCTS : translates
```

The Power BI model uses three separate analytical facts—order, order-category, and seller-order—connected only to shared date and customer-state dimensions. This prevents item-level joins from duplicating order-level KPIs. See [the complete data model](docs/data_model.md).

![Power BI Data Model](images/data_model.png)

## Dashboard

### Executive Overview

![Executive Overview](images/executive_overview.png)

The page contains five headline KPI cards, a year slicer, monthly order volume, and monthly on-time delivery trend.

### Delivery Performance Analysis

![Delivery Performance Analysis](images/delivery_performance_analysis.png)

The page uses a shared year slicer and compares customer-state delay rates, product-category lead times, and the ten highest-risk sellers by dispatch on-time performance. State and category visuals use minimum-volume rules, while the seller table requires at least 100 eligible dispatch orders.

## Key Findings

1. **Fulfillment performance deteriorated sharply during peak periods.** Among complete high-volume months from January 2017 through August 2018, on-time delivery fell to **85.69% in November 2017** and reached a low of **78.64% in March 2018**, when **1,496 orders were late**. Performance recovered to **98.64% by June 2018**, indicating a concentrated operational disruption rather than a permanently low service level.
2. **Delivery risk was geographically concentrated.** Among states with at least 500 eligible delivered orders, Maranhão (`MA`) had a **19.67% delay rate**, compared with the portfolio-wide delay rate of **8.11%** and **5.89% in São Paulo (`SP`)**. MA was therefore about **2.4 times worse than the overall network** and **3.3 times worse than SP**.
3. **Operational risk was concentrated in specific categories and sellers.** `office_furniture` averaged **20.64 delivery days**, about **64% above** the overall average of 12.56 days. Among sellers with at least 100 eligible dispatch orders, the weakest seller achieved only a **49.07% dispatch on-time rate**; the bottom ten ranged from **49.07% to 67.91%**, identifying a targeted seller-management opportunity.

The findings and their operational implications are documented in [Business Insights](docs/business_insights.md). Results can be reproduced with `sql/04_kpis_and_analysis.sql`.

## Operational Recommendations

- Investigate the February–March 2018 disruption by state, seller dispatch performance, and product category before treating it as a uniform network issue.
- Prioritize carrier-routing and promise-date calibration in high-delay customer states, while retaining minimum-order thresholds to avoid small-sample overreaction.
- Review packaging, inventory placement, handling time, and carrier selection for office furniture and other bulky categories.
- Place high-volume sellers with weak dispatch-on-time performance into a targeted service-level improvement program.

## Repository Structure

```text
.
├── README.md
├── data/
│   └── README.md
├── docs/
│   ├── 00_seven_day_plan_zh.md
│   ├── 01_setup_and_import_zh.md
│   ├── 02_sql_analysis_zh.md
│   ├── 03_power_bi_zh.md
│   ├── 04_github_zh.md
│   ├── business_insights.md
│   └── data_model.md
├── images/
│   ├── executive_overview.png
│   ├── delivery_performance_analysis.png
│   ├── data_model.png
│   └── README.md
├── scripts/
│   └── download_data.ps1
└── sql/
    ├── 01_create_tables.sql
    ├── 02_data_quality_checks.sql
    ├── 03_create_power_bi_views.sql
    ├── 04_kpis_and_analysis.sql
    └── 05_power_bi_measures.dax
```

## How to Reproduce

1. Install PostgreSQL with pgAdmin and the latest 64-bit Power BI Desktop.
2. Run `scripts/download_data.ps1`, or manually download the six required CSV files.
3. Create a PostgreSQL database named `olist_supply_chain`.
4. Run `sql/01_create_tables.sql` and import the CSV files with pgAdmin.
5. Run `sql/02_data_quality_checks.sql` and document the results.
6. Run `sql/03_create_power_bi_views.sql`, followed by `sql/04_kpis_and_analysis.sql`.
7. Connect Power BI to the five analytical views and create the measures in `sql/05_power_bi_measures.dax`.
8. Build the two dashboard pages, validate them against the SQL outputs, and save the screenshots in `images/`.

Implementation details, metric definitions, and model assumptions are documented in the `docs/` folder.

## Limitations

- The dataset is historical and anonymized; findings are suitable for a portfolio case study, not a current assessment of Olist operations.
- Final-mile delivery is influenced by sellers, carriers, geography, customer availability, and promise-date logic. Seller-associated customer delivery is not interpreted as seller causality.
- State and category comparisons use minimum sample sizes, but the project does not control for distance, package weight, weather, carrier, or service level.
- Currency values are reported in Brazilian reais as provided by the source data.
