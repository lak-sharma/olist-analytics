# Python and Development Environment Setup — Evidence Record

## Verified from archive
| Item | Evidence | Status |
|---|---|---|
| Python version | `venv/pyvenv.cfg` and `docs/vscode_postgresql_setup.md` record Python 3.14.5 | Archive evidence; not re-run on the current machine |
| Virtual environment | `venv/` folder exists | Present; excluded from package |
| VS Code interpreter | `.vscode/settings.json` points to `${workspaceFolder}\venv\Scripts\python.exe` | Configured in workspace file |
| VS Code extensions | Recommendations include Python, Jupyter and PostgreSQL extensions | Recommendations only; installed state not verified |
| Notebook | `01_environment_check.ipynb.ipynb` has two code cells that print `sys.executable`; both have stream outputs | Limited evidence; no notebook outputs are preserved as structured results |
| Package snapshot | `requirements-lock.txt` exists | Snapshot file present |
| Database libraries | SQLAlchemy 2.1.6, psycopg2-binary 2.9.13, pandas 3.1.0, python-dotenv 1.2.4, ipykernel 7.4.0, matplotlib 3.11.2 and numpy 2.5.4 are recorded in setup note / package snapshot | Recorded, not freshly tested |

## PostgreSQL / VS Code note
`docs/vscode_postgresql_setup.md` records:
- Windows service name `postgresql-x64-18`, status Running (based on the user's PowerShell output referenced by that note).
- Host `localhost`, port `5432`, database `olist`, user `postgres`.
- Exact PostgreSQL server version is marked `FILL IN`.
- VS Code PostgreSQL connection tests 1–7 are marked `not run`.
- The note explicitly says the current database state needs to be verified.

These values are recorded from prior setup evidence; the current database state has not been verified.

## Credentials and Git
- A local `.env` file containing a database credential was included in the project archive. Do not distribute it; rotate the credential and update the local configuration.
- `.gitignore` excludes `.env`, `.env.*` (with an exception for `.env.example`), `venv/`, `.venv/`, caches, logs, raw/processed data and PBIX files.
- The archive's placeholder file is named `env.example`, not `.env.example`.
- Because the uploaded ZIP contains a real local credential, rotate/change that database password and replace the local `.env` value. Do not distribute the original archive.
- `scripts/check_no_secrets.py` is present, but no execution log or result is supplied.

## Required next verification
1. On the user's machine, activate the project environment and run `python --version` and `python -m pip list`.
2. Confirm `sys.executable` in the notebook matches the intended `venv`.
3. Run `sql/00_vscode_connection_test.sql` one query at a time in the `olist` connection and record actual results in `vscode_postgresql_setup.md`.
4. Rotate the exposed password, update local `.env`, and confirm `.env` remains ignored by Git.
