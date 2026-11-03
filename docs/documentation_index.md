# Documentation Index

This folder contains project notes, source profiling, table definitions, transformation decisions, and validation records for the Olist E-Commerce Analytics project.

| File | Purpose |
|---|---|
| `project_overview.md` | Business objective, stakeholders, workflow, tools, and current project status |
| `project_folder_structure.md` | Observed project layout and directory conventions |
| `../SOURCE.md` | Dataset provenance, license notes, and source CSV inventory |
| `environment_setup.md` | Python environment, packages, workspace configuration, and security notes |
| `database_setup.md` | PostgreSQL configuration and checks still requiring live verification |
| `vscode_postgresql_setup.md` | VS Code/PostgreSQL connection workflow and unfilled verification results |
| `raw_load_validation.csv` | Source CSV and historical database row-count reconciliation |
| `raw_load_validation.md` | Raw loading method, historical evidence, limitations, and decision |
| `profiling_report.md` | File-level profiles, anomalies, and outstanding profiling work |
| `customer_identifier_analysis.md` | Customer identifiers, order-status distribution, and repeat-order findings |
| `data_dictionary.md` | Source columns, meanings, types, relationships, and limitations |
| `table_grain_and_relationships.md` | Table grain, join keys, and fact-table fan-out risks |
| `transformation_log.csv` | Structured register of transformation rules, validation, and decisions |
| `transformation_log.md` | Transformation status definitions and decision process |
| `staging_validation.md` | Staging SQL review and unverified validation checks |
| `quality_checks.md` | Data-quality test register and implementation issues |
| `quality_report.md` | Results and investigation actions for quality checks |
| `documentation_coverage_checklist.md` | Status of documentation deliverables and remaining evidence gaps |

## Supporting project files

The project archive contains `SOURCE.md`, `logs/raw_load.log`, Python scripts, SQL scripts, `.gitignore`, `env.example`, a package snapshot, and a VS Code setup note. A `README.md` was not present in the supplied project archive. The project archive also contained a local `.env` file; do not redistribute it, and rotate its credential before using or sharing the archive again.

## File boundaries

This folder contains documentation only. Raw source CSVs, the virtual environment, Git metadata, local credentials, logs, executable scripts, SQL scripts, and Power BI binaries belong in their relevant project locations rather than in this documentation-only ZIP. Supporting files may be referenced by relative path when they are part of the full project.
