#!/bin/sh
set -eu
DIR="$(dirname "$0")"
psql -X -v ON_ERROR_STOP=1 -d postgres \
  -v "postgres_password=${POSTGRES_PASSWORD}" \
  -v "dba_password=${SRJ_DBA_PASSWORD}" \
  -v "monitor_password=${SRJ_MONITOR_PASSWORD}" \
  -v "repl_password=${SRJ_REPL_PASSWORD}" \
  -f "$DIR/00-roles.sql"
