# Documentation Index

**Package date:** 2 November 2026  
**Coverage:** Olist E-Commerce Analytics handbook Sections 1–13.3 only.

| File | Purpose |
|---|---|
| `project_overview.md` | Business objective, stakeholders, workflow and tools |
| `project_folder_structure.md` | Actual folder layout and conventions |
| `dataset_source_and_inventory.md` | Provenance recorded in SOURCE.md and CSV inventory |
| `environment_setup.md` | Python, VS Code, packages, Git and credential evidence |
| `database_setup.md` | PostgreSQL configuration evidence and pending checks |
| `raw_load_validation.csv` | Machine-readable CSV/database row-count reconciliation |
| `raw_load_validation.md` | Raw loading process, evidence, warnings and decision |
| `profiling_report.md` | File-level profiling metrics and unresolved profile tasks |
| `customer_identifier_analysis.md` | `customer_id` vs `customer_unique_id` findings |
| `data_dictionary.md` | Field meanings, raw/expected types, relationships and limitations |
| `table_grain_and_relationships.md` | Table grain, joins and fact-to-fact fanout warning |
| `transformation_log.csv` | Detailed transformation decision register |
| `transformation_log.md` | Handbook Section 12.4 structure and status interpretation |
| `staging_validation.md` | Staging SQL review and validation status |
| `quality_checks.md` | DQ-001 to DQ-005 and additional test register |
| `quality_report.md` | Section 13.3 report format with evidence-based statuses |
| `documentation_coverage_checklist.md` | Coverage audit for Sections 1–13.3 |

## Supporting project files
The ZIP package also includes the relevant original `SOURCE.md`, `logs/raw_load.log`, `scripts/`, `sql/`, `.gitignore`, `env.example`, and the existing VS Code setup note where available.

## Security / exclusions
The package deliberately excludes `.env`, `venv/`, `.git/`, raw CSV files and PBIX binaries. No passwords or private connection strings should be distributed.
