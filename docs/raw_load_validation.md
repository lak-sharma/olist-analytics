# Raw Load Validation Report

**Load executions recorded:** 31 October and 3 November 2026  
**Evidence:** `logs/raw_load.log` and independently recounted CSV files  
**Current database state:** not re-queried; the counts below are historical load evidence.

## Purpose and method
The raw layer preserves source values without business transformations. The loader reads CSV fields as strings, retains blank fields as empty strings, loads chunks into temporary raw tables, compares source and database row counts, and then replaces the target raw table after the count check.

## Reconciliation
See `raw_load_validation.csv` for machine-readable records. All nine CSV row counts rechecked from the supplied archive agree with the database counts written in the load log.

| Raw table | CSV rows | Database rows in log | Result |
|---|---:|---:|---|
| orders | 99,441 | 99,441 | MATCH |
| order_items | 112,650 | 112,650 | MATCH |
| order_payments | 103,886 | 103,886 | MATCH |
| order_reviews | 99,224 | 99,224 | MATCH |
| customers | 99,441 | 99,441 | MATCH |
| sellers | 3,095 | 3,095 | MATCH |
| products | 32,951 | 32,951 | MATCH |
| geolocation | 1,000,163 | 1,000,163 | MATCH |
| category_translation | 71 | 71 | MATCH |
| **Total rows across files** | **1,550,922** | **1,550,922** | **MATCH** |

## Warnings and limitations
1. The log shows multiple initial load attempts for `olist_orders_dataset.csv`, followed by a validated load; the log does not explain why the earlier attempts were repeated.
2. `docs/raw_load_validation.csv` is present in the supplied ZIP and contains all nine source/table row-count comparisons. The CSV values agree with the successful load entries in the log.
3. The current `scripts/01_load_raw.py` in the ZIP does not match a reliable executable version: its temporary table name is a literal string (`load[table_name]_temp`) rather than interpolating the table name, and its encoding string is written as `utf -8-sig`. Therefore, do not assume the archived script exactly reproduces the successful log run.
4. The log proves the reported load-time row-count checks, not the present database state. The second logged run is dated 3 November 2026.
5. This is row-count reconciliation, not a complete semantic or key-integrity validation.

## Decision
**PASS — historical raw-load row-count reconciliation**, based on all nine CSV files and the successful log entries from 31 October and 3 November.  
**REVIEW — current reproducibility and live database state**, pending inspection of the current loader and read-only database checks.
