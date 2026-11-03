# Project Folder Structure and Conventions

The supplied project archive contains this layout (selected entries):

```text
olist-analytics/
├── data/
│   └── raw/                 # nine original Olist CSVs
├── docs/
│   └── vscode_postgresql_setup.md
├── logs/
│   └── raw_load.log
├── notebooks/
│   └── 01_environment_check.ipynb.ipynb
├── powerbi/                 # empty in supplied archive
├── scripts/
│   ├── 01_load_raw.py
│   ├── 02_profile_csvs.py
│   ├── 03_quality_check.py
│   ├── inspect_csvs.py
│   ├── test_db_connection.py
│   └── check_no_secrets.py
├── sql/
│   ├── 00_vscode_connection_test.sql
│   ├── 01_create_schemas_and_verify.sql
│   ├── 02_checking_rows_columns.sql
│   ├── 03_profilling_data.sql
│   ├── 04_create_staging.sql
│   └── 05_quality_checks.sql
├── .env                    # local credential file; do not share
├── .gitignore
├── env.example             # placeholder configuration; filename differs from .env.example
├── requirements-lock.txt
└── SOURCE.md
```

The archive also contains a large `venv/` directory and `.git/` metadata. They are not part of the documentation folder. A local `.env` file is present in the project archive and must not be shared.

## Folder responsibilities
| Path | Intended contents |
|---|---|
| `data/raw/` | Untouched original CSVs. |
| `data/processed/` | Reproducible processed exports, if later required. |
| `data/reference/` | Supporting source material, schema images and notes. |
| `sql/` | Numbered, rerunnable SQL scripts. |
| `scripts/` | Runnable Python scripts such as loader and profiling code. |
| `notebooks/` | Reproducible exploratory notebooks. |
| `docs/` | Data dictionary, validation, transformation, quality and project notes. |
| `powerbi/` | PBIX, theme and dashboard notes at the later visualization stage. |
| `logs/` | Operational execution logs. |
| `.env` | Local credentials; never distribute or commit. |
| `env.example` | Placeholder-only configuration; the filename currently omits the leading dot. |
| `SOURCE.md` | Source URL, retrieval date, revision, license and file inventory. |
| `README.md` | Project overview and reproducible setup instructions; not present in the supplied archive. |

## Naming and organization observations
- The supplied archive uses `env.example`. If the project adopts `.env.example` as its standard name, update references together; never put a real password in either file.
- The notebook filename ends in `.ipynb.ipynb`; rename only after confirming no external references depend on it.
- SQL filenames follow the current project naming, including the spelling `03_profilling_data.sql`. References should use the actual filenames until any deliberate rename is completed.
- `docs/raw_load_validation.csv` is present in the supplied archive; its nine row-count comparisons agree with successful entries in `logs/raw_load.log`.
- `README.md` is not present in the supplied project archive.
