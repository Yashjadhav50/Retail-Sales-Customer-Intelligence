# Retail Sales & Customer Intelligence

An end-to-end MySQL analytics project using the Brazilian Olist e-commerce dataset to investigate sales, customer retention, product performance and delivery reliability.

**Stack:** MySQL 8.0.46 · MySQL Workbench · Advanced SQL

## Highlights

- 1.55 million source records across nine relational tables and 99,441 orders.
- 14 core business analyses using joins, CTEs, recursive CTEs, window functions and conditional aggregation.
- Eight reusable analytical views and a parameterized stored procedure.
- Composite indexing reduced observed execution time from 45.70 ms to 5.94 ms for one benchmark query (87% reduction).

## Architecture

![Project architecture](Diagrams/architecture.png)

## Database design

![Database relationships](Diagrams/database.png)

Solid edges represent foreign keys; dashed edges represent logical analytical joins. Raw geolocation ZIP prefixes are not unique; use the ZIP-level view for geographic joins.

## Dataset

Source: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce). Download the nine CSV files from the source into `Tables/`. Consult the dataset license before redistributing the raw files.

| Table | Source rows |
|---|---:|
| customers | 99,441 |
| orders | 99,441 |
| order_items | 112,650 |
| order_payments | 103,886 |
| order_reviews | 99,224 |
| products | 32,951 |
| sellers | 3,095 |
| category_translation | 71 |
| geolocation | 1,000,163 |
| Total | 1,550,922 |

## Reproduce the project

1. Install MySQL 8.0 (8.0.18+ for EXPLAIN ANALYZE) and MySQL Workbench.
2. Download the dataset. Update the CSV paths in `SQL/03_import_data.sql` to your local directory. Use the corrected import script, not the initial failed version.
3. For a trusted local server, temporarily enable `local_infile` on server and client if needed. Run scripts in numerical order; import only into empty tables. Disable local importing afterward.
4. Verify row counts and foreign-key integrity before analysis. For expensive geolocation checks, run individual queries and adjust the Workbench read timeout if needed.

| Script | Purpose |
|---|---|
| 01_database_setup.sql | Create schema |
| 02_create_tables.sql | Define tables and constraints |
| 03_import_data.sql | Bulk import CSVs |
| 04_data_validation.sql | Validate counts, integrity and data quality |
| 05_data_cleaning.sql | Non-destructive cleaning views |
| 06_exploratory_analysis.sql | Seven exploratory analyses |
| 07_advanced_analysis.sql | Seven advanced analyses |
| 08_views_and_procedures.sql | Reusable KPI reporting |
| 09_query_optimization.sql | Index and execution plan comparison |

## Business analysis

Exploratory: revenue and average order value, monthly trends, category and state performance, payment methods, delivery performance and customer ratings.

Advanced: monthly growth and cumulative revenue, category ranking, repeat purchase rate, product Pareto analysis, RFM segmentation, monthly cohort retention and state-wise seller ranking.

Revenue means merchandise value for delivered orders, in BRL, excluding freight. It is not profit. Customer identity uses `customer_unique_id`. Order-level aggregation avoids multiplying item and review records. Missing delivery flags are excluded from delay-rate calculations.

## Business findings and recommendations

| Finding | Recommended action |
|---|---|
| 96,478 of 99,441 orders delivered (97.02%) | Monitor fulfillment exceptions by seller and region. |
| 7,826 of 96,470 valid deliveries were late (8.11%) | Investigate dispatch delays and regional logistics bottlenecks. |
| On-time orders averaged 4.29/5 vs 2.57/5 for late orders | Prioritize delivery reliability and track customer satisfaction; association does not prove causation. |
| Q1 2018 merchandise revenue: R$ 2,704,438.38; AOV: R$ 131.11 | Track monthly revenue and order value alongside delivery KPIs. |
| 261,831 exact duplicate geolocation rows identified | Use deduplicated and ZIP-level views to prevent inflated joins. |

![Delivery ratings](Screenshots/Delivery_Ratings.png)

![Quarterly sales report](Screenshots/Quarterly_Sales_Report.png)

## Query optimization

Composite index: `orders(order_status, order_purchase_timestamp)`.

| Metric | Without index | With index | Reduction |
|---|---:|---:|---:|
| Observed execution time | 45.70 ms | 5.94 ms | 87.00% |
| Estimated optimizer cost | 9,960 | 4,482 | 55.00% |
| Rows emitted by scan | 99,441 | 7,069 | 92.89% |
| Matching orders | 7,069 | 7,069 | Same result |

The January 2018 delivered-order count was tested using `IGNORE INDEX` and `FORCE INDEX` with `EXPLAIN ANALYZE`. The access path changed from a full table scan to a covering index range scan. These are observed results from one comparison, not a general speed guarantee or a repeated-run median.

![Before optimization](Screenshots/Query_Before_Optimization.png)

![After optimization](Screenshots/Query_After_Optimization.png)

## Skills demonstrated

Relational modeling · SQL joins · CTEs · recursive CTEs · window functions · CASE · aggregation · views · stored procedures · composite indexing · execution plans · data validation · customer analytics.
