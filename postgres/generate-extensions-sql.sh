#!/bin/sh
set -eu

DB="${1:?database name is required}"
MANIFEST="${EXTENSIONS_MANIFEST:-/usr/local/share/postgres/extensions.tsv}"

awk -F '\t' -v db="$DB" '
NR == 1 { next }
$1 != "" && $6 == db {
  if ($1 !~ /^[a-z0-9_-]+$/ || ($5 != "" && $5 !~ /^[a-z0-9_-]+$/)) {
    print "ERROR: invalid manifest identifier for " $1 > "/dev/stderr"
    exit 1
  }
  sql = "CREATE EXTENSION IF NOT EXISTS \"" $1 "\""
  if ($5 != "") {
    sql = sql " WITH SCHEMA \"" $5 "\""
  }
  print sql ";"
}
' "$MANIFEST"
