#!/bin/sh
set -eu
psql -X -v ON_ERROR_STOP=1 -d postgres <<'SQL'
SELECT 'CREATE DATABASE analytics' WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'analytics') \gexec
GRANT CONNECT ON DATABASE analytics TO dbuser_dba, dbuser_monitor;
SQL
