# 1. Project Overview and Learning Roadmap

**Project:** Olist E-Commerce Sales and Customer Performance Analytics  
**Dataset:** Brazilian E-Commerce Public Dataset by Olist  
**Database:** PostgreSQL (`olist`)  
**Last documentation update:** 1 November 2026

> **Evidence note:** This file documents the project purpose, planned workflow, tools, concepts, and recorded source-data inventory. 

## 1.1 Business Objective

The main business question is:

**What is driving revenue and customer satisfaction, and where are the operational risks?**


| Questions the project should help answer |
|------|
| How do order volume and revenue change over time? Which product categories and regions contribute most? What is the average order value? |

| How reliably are orders delivered? Where are delivery delays concentrated? Are missing delivery timestamps being distinguished from genuine late deliveries? |

| How are review scores distributed? What does the data show about repeat purchasing? Is late delivery associated with lower review scores? |

### Intended analytical outcomes

- Establish a documented and reproducible data pipeline.
- Validate source files and database loads before analysis.
- Identify data-quality risks involving keys, missing values, relationships, dates, and financial amounts.
- Build a documented analytical model with clear table grain and relationships.
- Use SQL and Python for analysis, then communicate verified findings in Power BI and project documentation.

These are analysis objectives, not findings. Conclusions should only be added after the relevant checks and analysis have been run and their outputs retained.

## 1.2 Workflow

The intended workflow is:

**Dataset acquisition → Raw storage → Profiling → Cleaning and staging → Data-quality checks → Analytical model → SQL analysis → Python exploratory analysis → Power BI → Executive summary**


### Source-data inventory and recorded row counts

The following row counts are the project’s recorded CSV/raw-table counts. The historical raw-load validation notes state that each CSV count matched its corresponding database raw-table count.

| Source file / table | Recorded rows |
|---|---:|
| `olist_orders_dataset.csv` / `orders` | 99,441 |
| `olist_order_items_dataset.csv` / `order_items` | 112,650 |
| `olist_order_payments_dataset.csv` / `order_payments` | 103,886 |
| `olist_order_reviews_dataset.csv` / `order_reviews` | 99,224 |
| `olist_customers_dataset.csv` / `customers` | 99,441 |
| `olist_sellers_dataset.csv` / `sellers` | 3,095 |
| `olist_products_dataset.csv` / `products` | 32,951 |
| `olist_geolocation_dataset.csv` / `geolocation` | 1,000,163 |
| `product_category_name_translation.csv` / `category_translation` | 71 |

**Interpretation:** matching row counts support that the recorded raw load did not lose or add rows relative to those CSVs. Row-count equality alone does not prove that every value was loaded correctly, that data types are appropriate, or that relationships and business rules are valid.

## 1.3 Tools: Essential Versus Optional

| Tool | Role in this project | Use |
|---|---|---|
| PostgreSQL | Stores relational data and executes SQL queries. | Essential |
| pgAdmin or DBeaver | Connects to PostgreSQL and provides a graphical SQL editor. | Choose one; either is sufficient |
| Python and pandas | Profiles CSVs, validates data, transforms data, and performs exploratory analysis. | Essential |
| SQLAlchemy and `psycopg2-binary` | Allow Python code to connect to PostgreSQL. | Used by the Python/database workflow where required by project scripts |
| `python-dotenv` | Reads local configuration such as database settings from `.env`. | Recommended for local configuration |
| VS Code or Jupyter | Provides an editor and/or notebook environment for Python work. | Choose the workflow that works best; VS Code can support both |
| Excel | Spot-checks small samples and totals. | Optional; do not open and resave original raw CSV files as a substitute for controlled processing |
| Git | Tracks project changes and helps recover earlier versions. | Strongly recommended |
| GitHub | Hosts a repository for collaboration or portfolio presentation. | Optional until publishing is intended |
| Power BI Desktop | Builds the interactive analytical report. | Required for the planned Power BI deliverable; Windows desktop application |

### Project safety and reproducibility practices

- Keep original source CSVs unchanged in `data/raw/`.
- Keep credentials in the local `.env` file and do not commit it to Git.
- Use the project virtual environment when running Python scripts and notebooks.
- Record package versions in the project’s dependency lock/snapshot file.
- Run commands from the project root so relative file paths resolve consistently.
- Save important query outputs and validation logs under `docs/` or `logs/` with descriptive filenames.
- Label a check as **not run** if no execution evidence exists. Do not infer success merely because a script exists.

## 1.4 Concepts Before Starting

| Term | Simple explanation in this project |
|---|---|
| Terminal | A text interface for running operating-system commands. |
| PowerShell / Command Prompt | Windows command-line shells. Some commands and syntax differ between them. |
| Python interpreter | The program that executes Python code. |
| Virtual environment | A project-specific Python environment that isolates installed packages from other projects. |
| Python package | Reusable code installed into the environment, such as pandas. |
| Database server | The running PostgreSQL service that stores and serves database data. |
| Database client | A program such as pgAdmin or DBeaver that connects to PostgreSQL. |
| SQL query editor | The area in a database client where SQL statements are written and executed. |
| Jupyter Notebook | An interactive document containing code cells and explanatory text. |
| Schema | A namespace within a PostgreSQL database used to organize tables, such as `raw`, `staging`, or `analytics`. |
| Table / row / column | A table stores records; each row is a record; each column stores one attribute. |
| Raw data | Source values retained as received, without analytical transformations. |
| Staging table | A prepared working table where types and validation rules can be applied while raw data remains preserved. |
| Data profiling | Examining row counts, column types, missing values, distinct values, and potential anomalies. |
| Data-quality check | A test of a specific rule, such as key uniqueness, valid ranges, or referential integrity. |
| Primary key / candidate key | A column or column combination intended to identify a record uniquely. |
| Foreign key / relationship | A link between records in different tables, such as an order item referencing an order. |
| Grain | What one row represents in a table—for example, one order, one order item, or one payment record. |
| NULL | A marker for missing or unknown data; it is not the same as zero or an empty string. |
| Exploratory data analysis (EDA) | Summarizing and visualizing data to understand patterns, outliers, and relationships. |
| Data model | The set of fact and dimension tables and their relationships used for analysis. |
| KPI | A defined metric used to monitor performance; its formula and grain should be documented. |
| Reproducibility | The ability to repeat a workflow and obtain explainable results using recorded inputs, code, and environment details. |



**Document status:** Project overview and roadmap documentation. This file records the intended workflow and the currently documented source inventory; it is not a claim that the entire analytics pipeline has been completed.
