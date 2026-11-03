# Documentation Coverage Checklist

| Project stage | Expected evidence | Documentation / source evidence | Status | Remaining work |
|---|---|---|---|---|
| Project definition | Objective, stakeholders, workflow, tools | `project_overview.md` | Documented | Update as project scope changes |
| Folder conventions | Actual project layout and directory purpose | `project_folder_structure.md`, project archive | Documented with observations | Add a root `README.md` to the project when ready |
| Dataset provenance | Source URL, retrieval date, revision, license, file inventory | `../SOURCE.md`, raw CSV files | Present; source URL formatting needs a small correction in root `SOURCE.md` | Correct the trailing character in the URL and verify license wording before publication |
| Environment | Python environment and package evidence | `environment_setup.md`, `requirements-lock.txt`, notebook | Partially verified from archive | Recheck interpreter and packages on the working machine |
| Database connection | Database, user, schemas, tables, server version | `database_setup.md`, `vscode_postgresql_setup.md`, SQL connection test | Not fully verified | Run read-only connection tests and record actual outputs |
| Credential safety | Ignore rules and safe configuration template | `.gitignore`, `env.example`, `environment_setup.md` | Requires action | Rotate the credential included in the uploaded archive; keep `.env` out of shared files |
| Raw load | Reproducible loader and execution log | `scripts/01_load_raw.py`, `logs/raw_load.log` | Historical execution evidenced; current script has defects | Correct the temporary-table name and encoding string, then test on a safe database copy |
| Raw row-count validation | CSV/table counts for each source file | `raw_load_validation.csv`, `raw_load_validation.md`, `logs/raw_load.log` | Historical reconciliation documented | Re-query current database if present-state confirmation is needed |
| Profiling | Row/column counts, missing values, duplicates, key and category checks | `profiling_report.md`, profiling scripts | Partial | Complete remaining key, date-parse, category, and relationship checks |
| Customer identifiers | Identifier cardinalities and repeat-order logic | `customer_identifier_analysis.md`, raw CSVs, profiling SQL | Partial | Correct the duplicated reverse-mapping query and record its actual result |
| Dictionary and grain | Column definitions, types, keys, join caveats | `data_dictionary.md`, `table_grain_and_relationships.md` | Documented; observed types not fully re-queried | Confirm actual raw/staging types from PostgreSQL |
| Transformations | Rule, validation, result, status, owner/date | `transformation_log.csv`, `transformation_log.md`, `sql/04_create_staging.sql` | Rules documented; execution not verified | Fix inconsistent aliases, execute staging safely, and record outcomes |
| Staging validation | Row-count, cast, null, and status checks | `staging_validation.md`, `sql/04_create_staging.sql` | Not verified | Run and save actual results for each staged table |
| Data-quality tests | Key uniqueness, orphan items, score range, chronology, financial checks | `quality_checks.md`, `sql/05_quality_checks.sql`, `scripts/03_quality_check.py` | Partially documented; suite not fully valid/executed | Correct orphan-item SQL and Python check labels; execute and investigate results |
| Quality report | Test ID, test, result, status, investigation/action | `quality_report.md` | Format and historical status documented; staging results remain unverified | Populate with actual test results and assign investigation owners/dates |

## Overall status

The documentation describes the current evidence without treating the existence of a script as proof that it ran. Historical raw-load row-count checks are recorded for all nine CSVs. Current database state, staging creation, and most staging-level quality checks are not independently verified in the supplied archive.
