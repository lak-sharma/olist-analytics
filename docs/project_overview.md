# Olist E-Commerce Analytics — Project Overview

**Evidence cut-off:** 2 November 2026  
**Documentation boundary:** Handbook Sections 1–13.3 only.

## 1. Business objective
The handbook's central question is: **What is driving revenue and customer satisfaction, and where are the operational risks?**

The project is intended to support:
- **Head of Sales:** monthly revenue and order trends, category contribution, geographic performance and average order value.
- **Operations and Logistics Manager:** delivery timeliness, weaker seller/region performance, and the distinction between missing delivery dates and actual delays.
- **Customer Experience Lead:** review scores, repeat-customer behaviour, and the association between late delivery and lower ratings.

## 2. Workflow
Dataset acquisition → raw storage → profiling → cleaning → quality checks → analytical model → SQL analysis → Python EDA → Power BI → executive summary.

This documentation package records only the stages through the Section 13.3 quality-report format. Later stages are outside this package's scope.

## 3. Technologies evidenced in the project
| Technology | Evidence / status |
|---|---|
| PostgreSQL | Raw-load log reports successful writes to `raw.*`; exact server version not captured in the archive. |
| SQL | SQL scripts exist for schema setup, raw inspection, profiling, staging and quality checks. |
| Python / pandas | Loader, CSV inspection, profiling and database-check scripts exist. |
| SQLAlchemy / psycopg2 / python-dotenv | Present in `requirements-lock.txt`; the archived venv metadata records package versions. |
| VS Code | Workspace settings and extension recommendations exist; the setup note says some connection tests remain unrun. |
| Jupyter | An environment-check notebook exists, but contains only repeated interpreter-print cells. |
| Git | A `.git` directory and `.gitignore` are present in the archive. Remote publication is not evidenced. |
| Power BI Desktop | `powerbi/` exists but no PBIX file is included in the archive. |

## 4. Evidence principles
- A file's existence proves that an artifact was created, not that it was executed.
- `logs/raw_load.log` is execution evidence for the raw load at the time recorded.
- The CSVs are independently readable and their row counts were rechecked for this audit.
- No live database connection was made during this audit. Current database contents, schema state and current row counts are therefore not independently confirmed.
- Profiling metrics in `profiling_report.md` are computed directly from the supplied CSVs during this audit; they are not represented as PostgreSQL query output.
- SQL staging and quality scripts are treated as authored code, not as successful execution evidence.

## 5. Current high-level status
The source files, raw loading evidence, project scaffolding, SQL scripts and local Python environment artifacts exist. The main unfinished evidence chain is: reproducible profiling report → customer identifier investigation sign-off → data dictionary and grain documentation → staging execution and validation → corrected and executed quality suite → populated quality report.
