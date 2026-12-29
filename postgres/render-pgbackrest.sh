#!/bin/sh
set -eu

FULL="${PGBACKREST_RETENTION_FULL:-2}"
DIFF="${PGBACKREST_RETENTION_DIFF:-3}"
case "$FULL" in ''|*[!0-9]*) echo "ERROR: PGBACKREST_RETENTION_FULL must be digits" >&2; exit 1 ;; esac
case "$DIFF" in ''|*[!0-9]*) echo "ERROR: PGBACKREST_RETENTION_DIFF must be digits" >&2; exit 1 ;; esac

TEMPLATE=/etc/pgbackrest/pgbackrest.conf.template
TARGET=/etc/pgbackrest/pgbackrest.conf
TMP="$TARGET.tmp.$$"
sed \
  -e "s/\${PGBACKREST_RETENTION_FULL}/$FULL/g" \
  -e "s/\${PGBACKREST_RETENTION_DIFF}/$DIFF/g" \
  "$TEMPLATE" > "$TMP"
chmod 0600 "$TMP"
mv "$TMP" "$TARGET"
if [ "$(id -u)" = "0" ]; then
  chown postgres:postgres "$TARGET"
fi
