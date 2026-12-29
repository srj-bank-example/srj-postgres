#!/bin/sh
set -eu
psql -X -v ON_ERROR_STOP=1 -d postgres -c 'CREATE SCHEMA IF NOT EXISTS monitor; CREATE SCHEMA IF NOT EXISTS partman;'
for db in postgres analytics; do
  /usr/local/bin/generate-extensions-sql.sh "$db" | psql -X -v ON_ERROR_STOP=1 -d "$db" -f -
done
