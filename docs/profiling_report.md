# Raw Data Profiling Report

**Audit date:** 2 November 2026  
**Method:** pandas read of the nine archived CSVs as strings (`keep_default_na=False`, UTF-8 with BOM support). This is a file-level profile, not a PostgreSQL query run. Counts are computed from the supplied archive.

## Table-by-table profile

### `olist_customers_dataset.csv`
- Shape: 99,441 rows × 5 columns
- Likely grain: One row per customer_id; customer_unique_id repeats across customer records.
- Empty-string counts: No empty strings found
- Exact duplicate rows: 0
- ID-like column distinct counts: customer_id: 99,441 distinct / 0 repeated rows; customer_unique_id: 96,096 distinct / 3,345 repeated rows

### `olist_geolocation_dataset.csv`
- Shape: 1,000,163 rows × 5 columns
- Likely grain: Geolocation observation by ZIP prefix/location record; repeated and exact duplicate rows exist.
- Empty-string counts: No empty strings found
- Exact duplicate rows: 261,831
- ID-like column distinct counts: No ID-like column included in this simple scan

### `olist_order_items_dataset.csv`
- Shape: 112,650 rows × 7 columns
- Likely grain: One row per order_id + order_item_id (verify composite key); multiple rows per order are expected.
- Empty-string counts: No empty strings found
- Exact duplicate rows: 0
- ID-like column distinct counts: order_id: 98,666 distinct / 13,984 repeated rows; order_item_id: 21 distinct / 112,629 repeated rows; product_id: 32,951 distinct / 79,699 repeated rows; seller_id: 3,095 distinct / 109,555 repeated rows

### `olist_order_payments_dataset.csv`
- Shape: 103,886 rows × 5 columns
- Likely grain: One row per order_id + payment_sequential; multiple payments per order are expected.
- Empty-string counts: No empty strings found
- Exact duplicate rows: 0
- ID-like column distinct counts: order_id: 99,440 distinct / 4,446 repeated rows

### `olist_order_reviews_dataset.csv`
- Shape: 99,224 rows × 7 columns
- Likely grain: Review record grain; review_id is not unique in this file and order_id can repeat.
- Empty-string counts: review_comment_title: 87,656; review_comment_message: 58,247
- Exact duplicate rows: 0
- ID-like column distinct counts: review_id: 98,410 distinct / 814 repeated rows; order_id: 98,673 distinct / 551 repeated rows

### `olist_orders_dataset.csv`
- Shape: 99,441 rows × 8 columns
- Likely grain: Likely one row per order_id; order_id is unique in this file.
- Empty-string counts: order_approved_at: 160; order_delivered_carrier_date: 1,783; order_delivered_customer_date: 2,965
- Exact duplicate rows: 0
- ID-like column distinct counts: order_id: 99,441 distinct / 0 repeated rows; customer_id: 99,441 distinct / 0 repeated rows

### `olist_products_dataset.csv`
- Shape: 32,951 rows × 9 columns
- Likely grain: Likely one row per product_id; product_id is unique in this file.
- Empty-string counts: product_category_name: 610; product_name_lenght: 610; product_description_lenght: 610; product_photos_qty: 610; product_weight_g: 2; product_length_cm: 2; product_height_cm: 2; product_width_cm: 2
- Exact duplicate rows: 0
- ID-like column distinct counts: product_id: 32,951 distinct / 0 repeated rows

### `olist_sellers_dataset.csv`
- Shape: 3,095 rows × 4 columns
- Likely grain: Likely one row per seller_id; seller_id is unique in this file.
- Empty-string counts: No empty strings found
- Exact duplicate rows: 0
- ID-like column distinct counts: seller_id: 3,095 distinct / 0 repeated rows

### `product_category_name_translation.csv`
- Shape: 71 rows × 2 columns
- Likely grain: Translation mapping row; candidate key is product_category_name (not tested here).
- Empty-string counts: No empty strings found
- Exact duplicate rows: 0
- ID-like column distinct counts: No ID-like column included in this simple scan


## Cross-table / targeted observations
- Orders: purchase timestamps parse to a range from **2016-09-04 21:15:19** through **2018-10-17 17:30:18**. Order statuses: delivered 96,478; shipped 1,107; canceled 625; unavailable 609; invoiced 314; processing 301; created 5; approved 2.
- Customers: 99,441 customer rows and 99,441 distinct `customer_id` values; 96,096 distinct `customer_unique_id` values. 2,997 `customer_unique_id` values map to multiple `customer_id` values; no `customer_id` maps to more than one `customer_unique_id`.
- Orders per unique customer: 2,997 unique customer IDs have more than one order in this raw join; the maximum observed is 17. This is a descriptive raw-file result; no eligible order-status policy has been applied.
- Reviews: all observed `review_score` values are in the 1–5 range. `review_id` has 98,410 distinct values across 99,224 rows, so it is not unique in the supplied file; investigate before treating it as a key.
- Products: 610 product rows have an empty category value. A simple membership check against the translation file finds 623 product rows with category values absent from the translation keys; this includes empty category values and should not be interpreted as 623 distinct categories.
- Geolocation: 261,831 exact duplicate rows were found by pandas `DataFrame.duplicated()`. This is a profiling observation, not permission to delete records.
- Orders: empty values are present in approval and delivery timestamp columns. A missing delivered timestamp must not automatically be labelled late.

## Limitations / pending work
- The archive contains `sql/03_profilling_data.sql` and `scripts/02_profile_csvs.py`, but no saved terminal output, profiling log or completed handbook-formatted profiling report.
- The simple audit profile above records row/column counts, empty strings, exact duplicates and selected identifier cardinalities. It does not yet provide exhaustive per-column NULLs, candidate-key proofs for every table, all date parse failures, all category frequencies, or validated foreign-key coverage.
- The large geolocation file was fully read for this audit; for repeatable local profiling, consider chunking if memory is constrained.

## Decisions
- Preserve source CSVs unchanged.
- Investigate repeated `review_id` values and geolocation duplicates.
- Use `customer_unique_id` for person-level repeat-customer analysis only after documenting eligibility policy.
- Keep missing delivery timestamps separate from late delivery.
- Do not remove or coerce anomalous values without an explicit transformation decision and validation.
