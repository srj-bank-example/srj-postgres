#!/bin/sh
set -eu
LOG_DIR="${PGBADGER_LOG_DIR:-/pg/log}"
REPORT_DIR="${PGBADGER_REPORT_DIR:-/var/www/pgbadger}"
REFRESH="${PGBADGER_REFRESH_SECONDS:-300}"
JOBS="${PGBADGER_JOBS:-1}"
mkdir -p "$REPORT_DIR" /tmp/nginx
cat > "$REPORT_DIR/index.html" <<'HTML'
<!doctype html><meta http-equiv="refresh" content="10"><title>pgBadger</title><p>Waiting for PostgreSQL JSON logs...</p>
HTML
nginx -e stderr -c /etc/nginx/pgbadger.conf
fingerprint() { ls -l "$LOG_DIR"/postgresql-*.json 2>/dev/null | awk '{print $5":"$6":"$7":"$8":"$9}' | sort | tr '\n' ';'; }
while :; do
  fp="$(fingerprint)"
  files="$(ls "$LOG_DIR"/postgresql-*.json 2>/dev/null || true)"
  if [ -n "$files" ]; then
    # shellcheck disable=SC2086
    pgbadger --format jsonlog --outdir "$REPORT_DIR" --jobs "$JOBS" --quiet $files || true
  fi
  sleep "$REFRESH"
done
