# PostgreSQL Database Setup — Evidence Record

## Configuration recorded by project files
- Database: `olist`
- Schemas expected: `raw`, `staging`, `analytics`
- Host/port recorded in VS Code setup note: `localhost:5432`
- User recorded in setup note: `postgres`
- Service recorded in setup note: `postgresql-x64-18` (Running, based on user-supplied PowerShell output)
- Exact PostgreSQL version: not recorded.

## SQL evidence
- `sql/01_create_schemas_and_verify.sql` creates the three schemas if absent and queries current database, schema list, server version/time and host/port.
- `sql/00_vscode_connection_test.sql` contains read-only connection and table checks.
- `logs/raw_load.log` records successful writes to `raw.orders`, `raw.order_items`, `raw.order_payments`, `raw.order_reviews`, `raw.customers`, `raw.sellers`, `raw.products`, `raw.geolocation` and `raw.category_translation`.

## What is not independently verified now
No live connection was made during this audit. The archive does not establish the current state of the database, current schema list, present table row counts, or exact PostgreSQL server version. The VS Code setup note itself marks its connection tests as not run.

## Safe next step
Run the read-only tests in `sql/00_vscode_connection_test.sql` using the VS Code connection profile for `olist`. Record each actual result in `docs/vscode_postgresql_setup.md`. Never paste or record the database password.
