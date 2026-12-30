#!/bin/sh
set -eu
psql -X -v ON_ERROR_STOP=1 -d postgres -c 'CREATE SCHEMA IF NOT EXISTS monitor; CREATE SCHEMA IF NOT EXISTS partman;'
for db in postgres analytics; do
  /usr/local/bin/generate-extensions-sql.sh "$db" > "/tmp/extensions-${db}.sql"
  while IFS= read -r stmt; do
    [ -n "$stmt" ] || continue
    echo "installing in ${db}: ${stmt}" >&2
    printf '%s\n' "$stmt" | psql -X -v ON_ERROR_STOP=1 -d "$db" -f -
  done < "/tmp/extensions-${db}.sql"
  rm -f "/tmp/extensions-${db}.sql"
done
