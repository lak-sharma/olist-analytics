# Olist E-Commerce Analytics

An end-to-end data analytics portfolio project using the Brazilian E-Commerce Public Dataset by Olist. The project uses **Python, PostgreSQL, SQL, Jupyter Notebook, and Power BI** to investigate sales performance, product categories, customer purchasing behaviour, and delivery experience.

> **Project status:** The Python files pass a syntax compilation check, the notebooks pass JSON validation, and the included secret scan passes on the reviewed project snapshot. The SQL workflow and Power BI report have been reviewed statically. A fresh end-to-end database run and a Power BI refresh/model audit have been performed in this review environment. See [`docs/FINAL_PROJECT_REVIEW.md`](docs/FINAL_PROJECT_REVIEW.md) before treating all metrics as fully validated.

## Business objective

Answer practical e-commerce questions:

- How many orders and how much eligible item revenue does the business generate?
- Which product categories and customer states contribute the most item revenue?
- How does item revenue change over time?
- How many customers place repeat orders?
- How reliably are delivered orders received by the estimated delivery date?
- How do delivery outcomes relate to customer review scores?
- How do sellers compare on order-level on-time delivery outcomes?

## Dashboard preview

The Power BI report contains four pages:

1. **Executive Overview** – headline order/revenue/delivery KPIs, category contribution, and revenue trend.
2. **Sales & Product** – category revenue, state geography, and Pareto/contribution analysis.
3. **Customer Behavior** – unique customers, repeat-customer rate, state/city distribution, and order frequency.
4. **Delivery & Satisfaction** – delivery volume/time, on-time and late rates, and review scores by delivery group.

Open [`powerbi/Olist_analysis_report.pbix`](powerbi/Olist_analysis_report.pbix) in Power BI Desktop. After opening it on another computer, update the PostgreSQL data-source credentials/server/database if prompted, then refresh and validate the KPI values.

### Executive Overview

![Executive Overview](docs/images/executive-overview.webp)

### Sales & Product

![Sales & Product](docs/images/sales-product.webp)

### Customer Behavior

![Customer Behavior](docs/images/customer-behavior.webp)

### Delivery & Satisfaction

![Delivery & Satisfaction](docs/images/delivery-satisfaction.webp)

## Technology stack

| Tool | Purpose |
|---|---|
| Python + pandas | CSV inspection, profiling, quality checks, and database loading |
| PostgreSQL | Raw, staging, and analytics schemas; SQL transformations and analysis |
| SQLAlchemy + psycopg2 | Python-to-PostgreSQL connection |
| Jupyter Notebook | KPI checks, exploratory analysis, and Pareto analysis |
| Power BI Desktop | Interactive report and business-facing visualisation |
| Git + GitHub | Version control and portfolio publication |

## Repository structure

```text
olist-analytics/
├── README.md
├── SOURCE.md
├── .env.example
├── .gitignore
├── requirements-lock.txt
├── data/
│   ├── raw/                 # Download source CSVs here;
│   └── processed/          
├── docs/
│   ├── FINAL_PROJECT_REVIEW.md
│   ├── SETUP_AND_EXECUTION.md
│   ├── KPI_DEFINITIONS.md
│   └── raw_load_validation.csv
├── Notebook/
│   ├── 01Checking_kpi.ipynb
│   ├── 02_exploratory_analysis.ipynb
│   └── 03_pareto_diagram.ipynb
├── powerbi/
│   └── Olist_analysis_report.pbix
├── scripts/
│   ├── 01_load_raw.py
│   ├── 02_profile_csvs.py
│   ├── 03_quality_check.py
│   ├── db_connection.py
│   ├── logging_config.py
│   ├── inspect_csvs.py
│   └── check_no_secrets.py
└── sql/
    ├── 00 Test database connection.sql
    ├── 01 Create database schemas.sql
    ├── 02 Inspect tables and columns.sql
    ├── 03 Profile data.sql
    ├── 04 Create staging tables.sql
    ├── 05 Check data quality.sql
    ├── 06 Build analytical views.sql
    └── 07 Answer business questions.sql
```

## Dataset

**Brazilian E-Commerce Public Dataset by Olist**. The source and attribution details are recorded in [`SOURCE.md`](SOURCE.md).

The workflow expects these nine CSV files in `data/raw/`:

- `olist_orders_dataset.csv`
- `olist_order_items_dataset.csv`
- `olist_order_payments_dataset.csv`
- `olist_order_reviews_dataset.csv`
- `olist_customers_dataset.csv`
- `olist_sellers_dataset.csv`
- `olist_products_dataset.csv`
- `olist_geolocation_dataset.csv`
- `product_category_name_translation.csv`

Download the dataset from the source linked in `SOURCE.md` and place the CSV files in `data/raw/`. The raw CSVs are intentionally excluded from GitHub to keep the repository lighter and to respect the source dataset's licensing and attribution requirements. The geolocation file is loaded into `raw.geolocation`; this project version does not create a `staging.geolocation` table because the current analytics views do not use it.

## Quick start

See [`docs/SETUP_AND_EXECUTION.md`](docs/SETUP_AND_EXECUTION.md) for full instructions. In brief:

1. Install Python, PostgreSQL, and Power BI Desktop (Windows for the Desktop application).
2. Clone/download this repository and download the source CSVs into `data/raw/`.
3. Create and activate a virtual environment; install `requirements-lock.txt`.
4. Copy `.env.example` to `.env` and set `DB_URL` for your local PostgreSQL database. Never commit `.env`.
5. Create the `olist` database in PostgreSQL.
6. Run the Python raw loader and profile/quality scripts.
7. Execute SQL files `00` through `07` in order, following the warning for SQL `04`.
8. Run the notebooks from the project root.
9. Open the PBIX report, update its data source if required, refresh, and reconcile its KPIs with SQL.

## Data pipeline

```olist-analytics/
│
├── README.md
├── SOURCE.md
├── .env.example
├── .gitignore
├── requirements-lock.txt
│
├── .vscode/
│   ├── extensions.json
│   └── settings.json
│
├── data/
│   ├── raw/
│   │   └── README.md
│   │
│   └── processed/
│       └── README.md
│
├── Notebook/
│   ├── 01Checking_kpi.ipynb
│   ├── 02_exploratory_analysis.ipynb
│   └── 03_pareto_diagram.ipynb
│
├── scripts/
│   ├── 01_load_raw.py
│   ├── 02_profile_csvs.py
│   ├── 03_quality_check.py
│   ├── check_no_secrets.py
│   ├── db_connection.py
│   ├── inspect_csvs.py
│   └── logging_config.py
│
├── sql/
│   ├── 00 Test database connection.sql
│   ├── 01 Create database schemas.sql
│   ├── 02 Inspect tables and columns.sql
│   ├── 03 Profile data.sql
│   ├── 04 Create staging tables.sql
│   ├── 05 Check data quality.sql
│   ├── 06 Build analytical views.sql
│   └── 07 Answer business questions.sql
│
├── powerbi/
│   └── Olist_analysis_report.pbix
│
└── docs/
    ├── Business_results.md
    ├── DATA_DICTIONARY.md
    ├── FINAL_PACKAGE_CONTENTS.txt
    ├── FINAL_PROJECT_REVIEW.md
    ├── GITHUB_PUBLISHING.md
    ├── KPI_DEFINITIONS.md
    ├── LINKEDIN_POST.md
    ├── SETUP_AND_EXECUTION.md
    ├── SQL_WORKFLOW.md
    │
    └── Images/
        ├── customer-behavior.webp
        ├── delivery-satisfaction.webp
        ├── executive-overview.webp
        └── sales-product.webp
```

## Key modelling choices

- `raw` preserves the source CSV values as text.
- `staging` converts dates and numeric fields, normalises empty strings to `NULL`, and adds primary/foreign-key constraints.
- `analytics.order_analysis` is designed at **one row per order**. Item and payment data are aggregated to order grain before joining, preventing join fan-out.
- `analytics.order_value` is one row per order with item revenue, freight charges, and item-line count.
- `analytics.payment_by_order` is one row per order with total recorded payment value.
- `analytics.dim_order_items` remains at order-item grain; `analytics.dim_products` is a product/category dimension.
- Customer repeat behaviour uses `customer_unique_id`, not `customer_id`, because a unique customer can have multiple customer IDs in the source data.
- The main eligible-sales analysis excludes `canceled` and `unavailable` orders. The all-order count and eligible-sales metrics must not be presented as if they share the same population.

## KPI definitions

The canonical definitions and caveats are in [`docs/KPI_DEFINITIONS.md`](docs/KPI_DEFINITIONS.md). In particular:

- **Eligible item revenue** = sum of `order_items.price` for orders whose status is not `canceled` or `unavailable`; freight is separate.
- **Eligible orders** = distinct orders whose status is not `canceled` or `unavailable`.
- **AOV** should be labelled as item revenue per eligible order and must use a denominator consistent with the revenue population.
- **On-time delivery rate** = delivered orders with both actual and estimated delivery dates where actual delivery is on or before the estimate, divided by delivered orders with both dates.
- **Repeat-customer rate** = customers with more than one eligible order divided by customers with at least one eligible order, using `customer_unique_id`.

## Validation and limitations

- The recorded raw-load validation report is `docs/raw_load_validation.csv`; the earlier run recorded matching source/database counts for all nine tables.
- The included Python files compile and the included notebook JSON structures validate in the review snapshot.
- The secret scan excludes `.env` by design and does not print credential values.
- SQL scripts were reviewed but not executed against your local PostgreSQL server during this final archive review.
- The PBIX file is present and its internal report definition identifies four pages. The actual Power BI model relationships, DAX formulas, refresh status, and slicer interactions still require verification inside Power BI Desktop.
- Screenshots suggest that the monthly revenue chart may be plotting daily-grain values and that the Pareto chart is too crowded. These are visual-review findings, not proof of a calculation error.
- The Olist dataset contains historical data; results describe that dataset period, not current e-commerce market conditions.

## License and attribution

This repository's analysis code is provided as a portfolio project. The Olist dataset is separately licensed; consult the source terms in [`SOURCE.md`](SOURCE.md) before reusing or redistributing dataset contents or report extracts. Attribute Olist and comply with the source dataset's stated CC BY-NC-SA 4.0 terms.

## Author / portfolio

[`Author`](Lakshay Sharma), [`LINKDIN`]()