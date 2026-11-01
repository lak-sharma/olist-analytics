# Raw Load Validation Report

## 1. Run Information

- Date run: 01-11-2026
- Python version: 3.14.5
- pandas version: 3.1.0
- SQLAlchemy version: 2.1.6
- psycopg2-binary version: 2.9.13
- Database name: `olist`

## 2. CSV and PostgreSQL Row Counts

| Source CSV | Raw table | CSV rows | Database rows | Difference | Status |
|---|---|---:|---:|---:|---|
| `olist_orders_dataset.csv` | `orders` | 99441 | 99441 | 0 | PASS |
| `olist_order_items_dataset.csv` | `order_items` | 112650 | 112650 | 0 | PASS |
| `olist_order_payments_dataset.csv` | `order_payments` | 103886 | 103886 | 0 | PASS |
| `olist_order_reviews_dataset.csv` | `order_reviews` | 99224 | 99224 | 0 | PASS |
| `olist_customers_dataset.csv` | `customers` | 99441 | 99441 | 0 | PASS |
| `olist_sellers_dataset.csv` | `sellers` | 3095 | 3095 | 0 | PASS |
| `olist_products_dataset.csv` | `products` | 32951 | 32951 | 0 | PASS |
| `olist_geolocation_dataset.csv` | `geolocation` | 1000163 | 1000163 | 0 | PASS |
| `product_category_name_translation.csv` | `category_translation` | 71 | 71 | 0 | PASS |
| **Total** | | **1650882** | **1650882** | **0** | **PASS** |

## 3. Mismatches

No row-count mismatches were identified in the results checked. All nine CSV row counts match their corresponding PostgreSQL raw-table row counts.

## 4. Warnings

- No row-count mismatches were observed.
- Matching row counts do not independently verify column-level accuracy, duplicates, or missing values.

## 5. Final Decision

- [x] PASS — all nine datasets have matching CSV and PostgreSQL row counts.
- [ ] FAIL — required checks failed.
- [ ] BLOCKED — validation could not be completed.

## 6. Evidence and Notes

- Evidence: PostgreSQL row-count query and CSV row-count results.
- Next step: Profile the raw data for column types, null values, duplicates, and key-field quality.