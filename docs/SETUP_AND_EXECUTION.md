# Setup and execution guide

This guide describes how another analyst can reproduce the Olist project locally. The raw CSV files and local database are not included in this repository.

## 1. Prerequisites

- Windows, macOS or Linux for Python/PostgreSQL work. Power BI Desktop is Windows-based.
- Python version compatible with the pinned packages in `requirements-lock.txt`.
- PostgreSQL server and a SQL client such as pgAdmin or DBeaver.
- Git (optional, for cloning).
- Power BI Desktop (for opening and refreshing the `.pbix` report).

## 2. Get the source data

1. Open the dataset URL in the root `SOURCE.md`.
2. Download and extract the Brazilian E-Commerce Public Dataset by Olist.
3. Place the nine CSVs listed in `data/raw/README.md` into `data/raw/`.
4. Keep the original filenames unchanged; the loader expects exact names.

## 3. Create a Python environment

From the repository root, in PowerShell:

```powershell
py -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install --upgrade pip
pip install -r requirements-lock.txt
```

If PowerShell blocks activation, use the appropriate local execution-policy approach for your machine or run the virtual environment's Python executable directly. Do not commit `.venv/`.

## 4. Configure PostgreSQL connection

1. Create a PostgreSQL database named `olist` (or use another name and update the connection URL).
2. Copy `.env.example` to `.env` in the repository root.
3. Edit `DB_URL` in `.env` to match your local server, username, password, port and database.
4. Do not share `.env`, paste its contents into tickets, or commit it to Git.

Example format (replace the placeholders locally):

```text
DB_URL=postgresql+psycopg2://USERNAME:PASSWORD@localhost:5432/olist
```

URL-encode reserved characters in the password where necessary.

## 5. Run Python scripts

Run from the repository root, in this order:

```powershell
python scripts/inspect_csvs.py
python scripts/02_profile_csvs.py
python scripts/01_load_raw.py
```

The raw loader expects all nine CSVs and writes them into the PostgreSQL `raw` schema. It validates each source row count against the inserted table count. It also writes `docs/raw_load_validation.csv` and appends logs under `logs/`. The validation CSV and logs are generated locally and are not committed by default.

After the staging schema has been created by the SQL workflow, run:

```powershell
python scripts/03_quality_check.py
python scripts/check_no_secrets.py
```

The security checker intentionally excludes `.env` and does not print matched credential values. It is a helpful scan, not a guarantee that every possible secret format is detected.

## 6. Execute SQL scripts

Open the SQL files in a PostgreSQL client and execute them in numerical order. Read [`SQL_WORKFLOW.md`](SQL_WORKFLOW.md) first. In particular, SQL file `04 Create staging tables.sql` drops and recreates project staging tables and listed analytics views. Back up any important database and verify the selected database before running it.

## 7. Run notebooks

Start Jupyter from the repository root:

```powershell
jupyter notebook
```

Open the notebooks in `Notebook/` and execute cells in order. Confirm each notebook uses the same eligible-order definition and customer identity definition as the SQL business analysis.

## 8. Open and refresh Power BI

1. Open `powerbi/Olist_analysis_report.pbix` in Power BI Desktop.
2. If prompted, update the PostgreSQL server/database and authentication details to your own local environment.
3. Refresh the model.
4. Compare the displayed KPIs with the SQL outputs using the same filters and denominator definitions.
5. Check relationships, DAX measures, slicers, cross-filtering and date granularity.

The report's existence in the repository does not mean another person's database credentials or local data source are embedded and ready to use.

## 9. Reproducibility checklist

- [ ] All nine CSV files are in `data/raw/`.
- [ ] `.env` contains a valid local `DB_URL` and is not tracked by Git.
- [ ] Raw table row counts match source CSV row counts.
- [ ] SQL scripts complete without errors.
- [ ] Staging data-quality checks have been reviewed, not merely run.
- [ ] Analytics view totals reconcile to staging totals.
- [ ] Notebook filters and KPI definitions match SQL.
- [ ] Power BI refresh succeeds and measures reconcile to SQL.
