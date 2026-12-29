#!/bin/sh
set -eu
if [ -f .env ]; then set -a; . ./.env; set +a; fi
COMPOSE="docker compose --env-file .env -f compose.yaml"
PGU="${POSTGRES_USER:-postgres}"
MONU="${SRJ_MONITOR_PASSWORD:-srj-local-monitor-pass}"
psql() { $COMPOSE exec -T postgres psql -X -v ON_ERROR_STOP=1 -U "$PGU" "$@"; }
val() { psql -d "$1" -tAc "$2" | tr -d '\r' | sed '/^$/d' | tail -n 1; }
fail() { echo "SMOKE ERROR: $*" >&2; exit 1; }
for s in postgres pgadmin pgbadger pghero powa pgtune ferretdb; do
  st="$(docker inspect --format '{{.State.Health.Status}}' "srj-postgres-${s}-1" 2>/dev/null || echo missing)"
  [ "$st" = "healthy" ] || fail "service $s is $st"
done
[ "$(val postgres 'SHOW archive_mode')" = "on" ] || fail "archive_mode off"
preload="$(val postgres 'SHOW shared_preload_libraries')"
[ -n "$preload" ] || fail "no shared_preload_libraries"
for row in $(awk -F '\t' 'NR>1 && $2!="" {print $1"|"$2"|"$3"|"$4"|"$5"|"$6"|"$7"|"$8}' postgres/extensions.tsv); do :; done
awk -F '\t' 'NR>1 && $2!="" {print $2}' postgres/extensions.tsv | while read -r lib; do
  ok="$(val postgres "SELECT EXISTS (SELECT 1 FROM pg_get_loaded_modules() WHERE file_name = '${lib}.so')")"
  [ "$ok" = "t" ] || { echo "SMOKE ERROR: preload $lib not loaded" >&2; exit 1; }
done
awk -F '\t' 'NR>1 && $1!="" {print $1"\t"$6"\t"$8}' postgres/extensions.tsv | while IFS="$(printf '\t')" read -r ext db sql; do
  ok="$(val "$db" "$sql")"
  [ "$ok" = "t" ] || { echo "SMOKE ERROR: extension $ext failed in $db: $ok" >&2; exit 1; }
done
[ "$(val analytics "SELECT time_bucket('1 hour', now()) IS NOT NULL")" = "t" ] || fail "analytics time_bucket"
[ "$(val postgres "SELECT count(*) FROM cron.job WHERE jobname='pgbackrest-full-backup'")" = "1" ] || fail "cron job missing"
for v in monitor.top_queries monitor.blocking_locks monitor.table_sizes; do
  [ "$(val postgres "SELECT to_regclass('$v') IS NOT NULL")" = "t" ] || fail "view $v missing"
  [ "$(val postgres "SELECT has_table_privilege('dbuser_monitor', '$v', 'SELECT')")" = "t" ] || fail "grant $v"
done
[ "$(val postgres "SELECT count(*) FROM pg_roles WHERE rolname IN ('dbuser_dba','dbuser_monitor','dbuser_repl')")" = "3" ] || fail "roles"
if $COMPOSE exec -T -e PGPASSWORD="$MONU" postgres psql -h 127.0.0.1 -U dbuser_monitor -d postgres -tAc 'SELECT 1' | grep -q '^1'; then :; else fail "password auth"; fi
if $COMPOSE exec -T -e PGPASSWORD=wrong postgres psql -h 127.0.0.1 -U dbuser_monitor -d postgres -tAc 'SELECT 1' >/dev/null 2>&1; then fail "wrong password accepted"; fi
psql -d postgres -c 'SELECT pg_switch_wal()' >/dev/null
i=0; while [ "$i" -lt 60 ]; do
  [ "$(val postgres "SELECT COALESCE(sum(archived_count),0) FROM pg_stat_archiver")" -ge 1 ] && [ "$(val postgres "SELECT COALESCE(sum(failed_count),0) FROM pg_stat_archiver")" = "0" ] && break
  i=$((i+1)); sleep 1
done
[ "$i" -lt 60 ] || fail "archiving"
$COMPOSE exec -T postgres pgbackrest --stanza=pg check >/dev/null || fail "pgbackrest check"
$COMPOSE exec -T postgres pgbackrest --stanza=pg --output=json info > /tmp/pgbackrest-info.json
python3 - <<'PY'
import json
d=json.load(open('/tmp/pgbackrest-info.json'))
b=[x for s in d for x in s.get('backup',[]) if x.get('type')=='full']
assert len(b)>=1, 'no full backup'
PY
psql -d postgres -c 'SELECT monitor.run_pgbackrest_full_backup()' >/dev/null
$COMPOSE exec -T postgres sh -c 'pgbackrest --stanza=pg --type=full backup' >/dev/null
psql -d postgres -c 'CREATE TABLE IF NOT EXISTS public.smoke_persistence(id int); INSERT INTO public.smoke_persistence VALUES (1);' >/dev/null
$COMPOSE restart postgres >/dev/null
i=0; until [ "$(docker inspect --format '{{.State.Health.Status}}' srj-postgres-postgres-1 2>/dev/null)" = "healthy" ]; do i=$((i+1)); [ "$i" -lt 60 ] || fail "restart"; sleep 2; done
[ "$(val postgres 'SELECT count(*) FROM public.smoke_persistence')" -ge 1 ] || fail "persistence"
docker run --rm --network srj-postgres-network "${MONGO_CLIENT_IMAGE:-mongo:8.3.18-noble}" mongosh --quiet --host ferretdb --port 27017 --eval 'db.getSiblingDB("smoke").items.insertOne({x:1}); if (db.getSiblingDB("smoke").items.countDocuments({x:1}) !== 1) quit(1)' >/dev/null || fail "ferretdb"
for u in "http://127.0.0.1:${PGADMIN_PORT:-18083}/misc/ping" "http://127.0.0.1:${PGBADGER_PORT:-18082}/" "http://127.0.0.1:${PGHERO_PORT:-18080}/" "http://127.0.0.1:${POWA_PORT:-18081}/" "http://127.0.0.1:${PGTUNE_PORT:-18079}/"; do
  i=0; ok=0; until [ "$i" -ge 20 ]; do
    if body="$(curl -fsSL "$u" 2>/dev/null)"; then case "$u" in *pgbadger*|*18082*) echo "$body" | grep -qi pgbadger && ok=1 || ok=0;; *) [ -n "$body" ] && ok=1;; esac; [ "$ok" = 1 ] && break; fi
    i=$((i+1)); sleep 5
  done
  [ "$ok" = 1 ] || fail "HTTP $u"
done
$COMPOSE exec -T postgres sh -c 'ls /pg/log/postgresql-*.json >/dev/null' || fail "json logs"
echo "SMOKE OK"
