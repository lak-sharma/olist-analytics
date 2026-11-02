# Dataset Source and Inventory

## Provenance recorded in `SOURCE.md`
- Dataset: Brazilian E-Commerce Public Dataset by Olist
- Source URL: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
- Date accessed recorded by project: **2026-10-31**
- Downloaded version recorded: **Version 2**
- License recorded: **CC BY-NC-SA 4.0**

These are the values written in the supplied `SOURCE.md`. This audit did not independently verify the live Kaggle page, revision history or current license terms. Review the license before redistribution or commercial use.

## File inventory rechecked from the supplied archive
CSV row counts below were independently read from the archived CSVs on 2 November 2026. File sizes are archive-extracted byte counts; they are not rounded decimal MB.

| CSV file | Rows | Columns | Size (bytes) | Presence |
|---|---:|---:|---:|---|
| `olist_customers_dataset.csv` | 99,441 | 5 | 9,033,957 bytes | Present |
| `olist_geolocation_dataset.csv` | 1,000,163 | 5 | 61,273,883 bytes | Present |
| `olist_order_items_dataset.csv` | 112,650 | 7 | 15,438,671 bytes | Present |
| `olist_order_payments_dataset.csv` | 103,886 | 5 | 5,777,138 bytes | Present |
| `olist_order_reviews_dataset.csv` | 99,224 | 7 | 14,451,670 bytes | Present |
| `olist_orders_dataset.csv` | 99,441 | 8 | 17,654,914 bytes | Present |
| `olist_products_dataset.csv` | 32,951 | 9 | 2,379,446 bytes | Present |
| `olist_sellers_dataset.csv` | 3,095 | 4 | 174,703 bytes | Present |
| `product_category_name_translation.csv` | 71 | 2 | 2,613 bytes | Present |

All nine expected CSV files are present. No extra CSV file was found in `data/raw/`.

## Dataset limits and provenance caveats
- The handbook describes approximately 100,000 orders from 2016–2018; actual purchase timestamps in the supplied orders CSV range from `2016-09-04 21:15:19` to `2018-10-17 17:30:18`.
- `SOURCE.md` does not contain row counts despite having an inventory heading; the table above fills that documentation gap based on the archive.
- The archive's CSVs are the source for the counts above. Database counts are supported separately by `logs/raw_load.log`.
