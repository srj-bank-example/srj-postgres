#!/bin/sh
set -eu
if ! pgbackrest --stanza=pg --type=full --start-fast backup; then
  echo "ERROR: initial pgBackRest backup failed" >&2
  pgbackrest --stanza=pg info >&2 || true
  for f in /var/log/pgbackrest/*.log; do
    [ -f "$f" ] && { echo "--- $f"; tail -n 80 "$f" >&2; }
  done
  exit 1
fi
pgbackrest --stanza=pg info
