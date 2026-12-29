#!/bin/sh
set -eu

DIR="$(dirname "$0")"
export PGHOST=/var/run/postgresql
export PGPORT=5432
export PGUSER="${POSTGRES_USER:-postgres}"

"$DIR/00-roles.sh"
"$DIR/10-databases.sh"
"$DIR/20-extensions.sh"

psql -X -v ON_ERROR_STOP=1 -d postgres -f "$DIR/30-monitoring.sql"
"$DIR/40-backup.sh"
psql -X -v ON_ERROR_STOP=1 -d postgres -f "$DIR/50-schedules.sql"
