#!/bin/sh
# Makes the apps' own database login, findmystuff_app: it reads and writes
# rows but can't create, change or drop tables; only the migrations, run as
# the administrator, change tables. The same on Azure (the db-setup job in
# deploy/azure/db-jobs.bicep) and in the local Docker stack.
#
# Run as the administrator (PGHOST, PGDATABASE, PGUSER, PGPASSWORD, and
# PGSSLMODE on Azure), with the new login's password in APP_PASSWORD. Safe
# to run again: tables the migrations make later get the same grants.
set -eu
psql -v ON_ERROR_STOP=1 -v app_password="$APP_PASSWORD" \
  -v admin="$PGUSER" -v db="$PGDATABASE" <<'SQL'
SELECT 'CREATE ROLE findmystuff_app LOGIN'
  WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'findmystuff_app')
\gexec
ALTER ROLE findmystuff_app WITH LOGIN PASSWORD :'app_password';
GRANT CONNECT, TEMPORARY ON DATABASE :"db" TO findmystuff_app;
GRANT USAGE ON SCHEMA public TO findmystuff_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO findmystuff_app;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA public TO findmystuff_app;
ALTER DEFAULT PRIVILEGES FOR ROLE :"admin" IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO findmystuff_app;
ALTER DEFAULT PRIVILEGES FOR ROLE :"admin" IN SCHEMA public
  GRANT USAGE, SELECT, UPDATE ON SEQUENCES TO findmystuff_app;
SQL

# Checked, not assumed: it signs in, and it can't make a table.
export PGUSER=findmystuff_app PGPASSWORD="$APP_PASSWORD"
psql -tAc 'SELECT 1' >/dev/null
if psql -c 'CREATE TABLE app_login_check (id int)' >/dev/null 2>&1; then
  psql -c 'DROP TABLE app_login_check' >/dev/null
  echo "findmystuff_app can create tables: refusing" >&2
  exit 1
fi
echo "findmystuff_app is ready: it signs in, and can't change tables"
