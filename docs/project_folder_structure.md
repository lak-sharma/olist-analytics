# Project Folder Structure and Conventions

The archive contains this project layout (selected entries):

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
├── .env                    # sensitive; deliberately excluded from this package
├── .gitignore
├── env.example             # name differs from handbook's .env.example
├── requirements-lock.txt
└── SOURCE.md
```

The archive also contained a large `venv/` directory and `.git/` metadata. They are not copied into the documentation ZIP.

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
| `.env.example` | Placeholder-only configuration; handbook spelling. |
| `SOURCE.md` | Source URL, retrieval date, revision, license and file inventory. |
| `README.md` | Project overview and reproducible setup instructions. |

## Naming and organization observations
- The supplied archive uses `env.example`, whereas the handbook calls for `.env.example`. Standardize only after confirming the intended workflow; never put a real password in either file.
- The notebook filename ends in `.ipynb.ipynb`; rename only after confirming no external references depend on it.
- SQL filenames differ from the handbook's sample names. This package preserves the supplied names and records their purpose rather than renaming them.
- `docs/raw_load_validation.csv` is referenced by the load log but is absent from the supplied archive.
- `README.md` is not present in the supplied archive.
