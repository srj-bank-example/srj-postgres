#!/bin/sh
set -eu
export POSTGRES_USER="${POSTGRES_USER:-postgres}"
export POSTGRES_PASSWORD="${POSTGRES_PASSWORD:-srj-local-admin-pass}"
export SRJ_DBA_PASSWORD="${SRJ_DBA_PASSWORD:-srj-local-dba-pass}"
export SRJ_MONITOR_PASSWORD="${SRJ_MONITOR_PASSWORD:-srj-local-monitor-pass}"
export SRJ_REPL_PASSWORD="${SRJ_REPL_PASSWORD:-srj-local-repl-pass}"
export PGBACKREST_RETENTION_FULL="${PGBACKREST_RETENTION_FULL:-2}"
export PGBACKREST_RETENTION_DIFF="${PGBACKREST_RETENTION_DIFF:-3}"
PGDATA="${PGDATA:-/var/lib/postgresql/data}"
PGBIN="${PGBIN:-/usr/lib/postgresql/18/bin}"
if [ "$(id -u)" = "0" ]; then
  mkdir -p "$PGDATA" /pg/log/pgBadger /pg/backup /var/run/postgresql /etc/pgbackrest
  chown -R postgres:postgres "$PGDATA" /pg/log /pg/backup /var/run/postgresql /etc/pgbackrest
  exec gosu postgres "$0" "$@"
fi
/usr/local/bin/render-pgbackrest.sh
PRELOAD_LIBS="$(awk -F '\t' 'NR > 1 && $2 != "" { print $7 "\t" $2 }' /usr/local/share/postgres/extensions.tsv | sort -n | cut -f2 | paste -sd, -)"
if [ -n "$PRELOAD_LIBS" ]; then
  OLD_IFS="$IFS"; IFS=","
  for lib in $PRELOAD_LIBS; do
    [ -f "$PGBIN/../lib/$lib.so" ] || { echo "ERROR: missing preload library $lib.so" >&2; exit 1; }
  done
  IFS="$OLD_IFS"
fi
TEMP_STARTED=0
cleanup() { if [ "$TEMP_STARTED" = 1 ]; then "$PGBIN/pg_ctl" -D "$PGDATA" -m immediate -w stop >/dev/null 2>&1 || true; fi; }
trap cleanup EXIT
trap 'cleanup; exit 1' INT TERM
if [ ! -f "$PGDATA/.srj-postgres-initialized" ]; then
  find "$PGDATA" -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null || true
  find /pg/backup -mindepth 1 -maxdepth 1 -exec rm -rf {} + 2>/dev/null || true
  "$PGBIN/initdb" -D "$PGDATA" --encoding=UTF8 --locale=C.UTF-8 --data-checksums \
    --username="$POSTGRES_USER" --auth-local=trust --auth-host=scram-sha-256 >/dev/null
  PRELOAD_OPT=""; [ -n "$PRELOAD_LIBS" ] && PRELOAD_OPT="-c shared_preload_libraries=$PRELOAD_LIBS"
  "$PGBIN/pg_ctl" -D "$PGDATA" -l /pg/log/init-postgres.log -w \
    -o "-c config_file=/etc/postgresql/postgresql.conf $PRELOAD_OPT -c listen_addresses=" start
  TEMP_STARTED=1
  i=0
  until "$PGBIN/pg_isready" -h /var/run/postgresql -p 5432 -q; do
    i=$((i + 1)); [ "$i" -le 60 ] || { echo "ERROR: temporary server did not become ready" >&2; exit 1; }; sleep 1
  done
  pgbackrest --stanza=pg stanza-create
  /docker-entrypoint-initdb.d/run.sh
  "$PGBIN/pg_ctl" -D "$PGDATA" -m fast -w stop
  TEMP_STARTED=0
  touch "$PGDATA/.srj-postgres-initialized"
fi
if [ -n "$PRELOAD_LIBS" ]; then
  exec "$PGBIN/postgres" -D "$PGDATA" -c config_file=/etc/postgresql/postgresql.conf -c "shared_preload_libraries=$PRELOAD_LIBS"
fi
exec "$PGBIN/postgres" -D "$PGDATA" -c config_file=/etc/postgresql/postgresql.conf
