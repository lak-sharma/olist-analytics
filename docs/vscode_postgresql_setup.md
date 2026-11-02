# VS Code + PostgreSQL setup (Olist Analytics)

**Prepared:** 2026-11-02 from an inspection of the project archive and the PowerShell output you
shared. **Items marked `FILL IN` can only be confirmed on your computer** and are not yet verified.
No password appears in this document; keep it that way.

## 1. Purpose
Use VS Code as the single workspace for the Olist project: write and run PostgreSQL queries,
browse the `olist` database, and run Python (SQLAlchemy) against the same database.

## 2. Environment facts

| Item | Value | Source |
|---|---|---|
| Project folder | `C:\Users\dell\OneDrive\Desktop\Data Analyst Project\Project\olist-analytics` | `logs/raw_load.log` |
| PostgreSQL service | `postgresql-x64-18`, status Running | your PowerShell output |
| PostgreSQL version (exact) | `FILL IN` (Test 3 below) | |
| VS Code version | `FILL IN` (`code --version` in a terminal) | |
| PostgreSQL extension and version | Microsoft "PostgreSQL" (`ms-ossdata.vscode-postgresql`), version `FILL IN` (Extensions view) | |
| Python (venv) | 3.14.5, folder `venv` | `venv/pyvenv.cfg` |
| Packages in the venv | SQLAlchemy 2.1.6, psycopg2-binary 2.9.13, pandas 3.1.0, python-dotenv 1.2.4, ipykernel 7.4.0, matplotlib 3.11.2, numpy 2.5.4 | `venv/Lib/site-packages` |

## 3. Why this extension
Microsoft's PostgreSQL extension offers connection profiles, schema and table browsing, query
editing with IntelliSense, and saving results (JSON, CSV, Excel). It is the one primary
extension; do not install a second PostgreSQL client alongside it. The alternative is SQLTools with
its PostgreSQL driver; switch only if this one does not suit you.

## 4. Connection configuration (no credentials)

| Setting | Value |
|---|---|
| Host | `localhost` |
| Port | `5432` |
| Database | `olist` |
| User | `postgres` |
| Password | typed once into the extension's own connection prompt. **Never** in a file. |

Python reads `DB_URL` from `.env` (format `postgresql+psycopg2://postgres:<PASSWORD>@localhost:5432/olist`).
The extension does **not** read `.env`; the two are configured separately but point at the same database.

## 5. Verification (run `sql/00_vscode_connection_test.sql`, one query at a time)

| Test | Query | Expected | Actual | Status |
|---|---|---|---|---|
| 1 | `current_database()` | `olist` | FILL IN | not run |
| 2 | `current_user` | `postgres` | FILL IN | not run |
| 3 | `version()` | a PostgreSQL 18 string | FILL IN | not run |
| 4 | schemas | `analytics`, `raw`, `staging` | FILL IN | not run |
| 5 | tables | the raw tables listed below (plus any staging tables you built) | FILL IN | not run |
| 6 | `raw.orders LIMIT 10` | ten rows | FILL IN | not run |
| 7 | row counts | see below | FILL IN | not run |

**Row counts to compare with (from `logs/raw_load.log`, load finished 2026-10-31 20:49).** The log is
evidence of the earlier load, not of the database's present state; Test 7 confirms the present state.

| Table | Rows in the load log |
|---|---|
| orders | 99,441 |
| order_items | 112,650 |
| order_payments | 103,886 |
| order_reviews | 99,224 |
| customers | 99,441 |
| sellers | 3,095 |
| products | 32,951 |
| geolocation | 1,000,163 |
| category_translation | 71 |

## 6. Daily SQL workflow in VS Code
1. Open the project folder (**File > Open Folder**), not individual files.
2. Click the elephant icon and connect with the saved profile for the `olist` database. Enter the
   password in the extension's prompt if asked.
3. Open a file in `sql/`. **Before running anything, check which connection is active**: the status
   bar at the bottom shows host, database and user. The database must say `olist`.
4. Select one query and use the extension's run control (or its commands in the Command
   Palette, `Ctrl+Shift+P`, typing "PostgreSQL"). Results appear in VS Code.
5. Edit, save (`Ctrl+S`), run again.
6. Avoid running against the wrong database: keep one connection profile per database, always
   read the status bar before running, and use only `SELECT` while exploring. The existing file
   `01_create_schemas_and_verify.sql` runs `CREATE SCHEMA IF NOT EXISTS`, which is safe to re-run;
   never run `DROP`, `TRUNCATE` or `DELETE` unless you have written down why.

## 7. Python workflow
- Interpreter: `.vscode/settings.json` points VS Code at `venv\Scripts\python.exe`. Confirm in the
  bottom-right status bar (or **Python: Select Interpreter**).
- Test: `python scripts/test_connection.py` (existing) or `python scripts/db_connection.py`
  (new reusable module; prints the database, user, server version and schemas, never the password).
- In your own scripts: `from db_connection import get_engine, get_connection`.
- Both routes must show the same database name and user (Tests 1 and 2).

## 8. Project settings added
`.vscode/settings.json` (merge with any existing file; do not overwrite): default interpreter,
auto-activation of the venv in the integrated terminal, notebook working folder = project root,
and exclusion of `venv` and `logs` from file watching and search. `.vscode/extensions.json`
recommends the Python, Jupyter and PostgreSQL extensions. Neither file contains credentials.

## 9. Troubleshooting

| Symptom | Check |
|---|---|
| Connection refused | `Get-Service postgresql*` is Running; host `localhost`; port 5432 |
| Password authentication failed | password typed in the extension prompt; `postgres` user; same login works in `psql` or Python |
| Database "olist" does not exist | wrong server, or typo in the database name |
| Schemas or tables not visible | refresh the connection tree; confirm Tests 4 and 5 return rows |
| Extension connects, Python fails | venv selected; `.env` present in the project root; `python scripts/db_connection.py` |
| Python connects, extension fails | re-create the connection profile; confirm the password |
| Password asked on every connect | re-enter it and choose the extension's option to remember it, if offered |
| Special characters in password break `DB_URL` | percent-encode them in `.env` (for example `@` becomes `%40`) |

## 10. Security
- `.env` is listed in `.gitignore` (and `.env.*`, with `!.env.example`); `venv/`, `logs/`, `*.log`,
  `data/raw/` and `*.pbix` are ignored too.
- Do not store the password in any `.vscode` file. After creating the profile, open **User** and
  **Workspace** `settings.json` and confirm no password text appears.
- Run `python scripts/check_no_secrets.py` before every commit. It lists any file that contains a
  connection string with a password (values never shown).
- Use a strong password. The project's current password is very short and a common word; change it
  (see the final response) and update `.env`.
- Connect as `postgres` (a superuser) only while learning; later create a read-only role for
  analysis work.

## 11. Verification summary
Not yet performed on your computer. Fill in Section 5, then record the date here:
**Configured and verified on:** `FILL IN`
