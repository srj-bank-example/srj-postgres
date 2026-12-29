# srj-postgres

Local-development PostgreSQL 18.7 stack with Pigsty-style extensions, backups, monitoring, and pinned tools. Images are built and smoke-tested only by GitHub Actions and published to GHCR.

## Quick start

```sh
docker compose pull
docker compose up -d
```

Ports are bound to `127.0.0.1`. Local credentials and fallbacks are documented in `.env.example`; copy it to `.env` to override them. Never commit `.env`.

| Service | Image | Upstream base image |
| --- | --- | --- |
| `postgres` | `ghcr.io/srj-bank-example/srj-postgres:18.7-1` | `debian:13.8-slim` |
| `pgadmin` | `dpage/pgadmin4:9.20.0` | |
| `pgbadger` | `ghcr.io/srj-bank-example/srj-postgres-pgbadger:14.0` | `alpine:3.25.1` |
| `pgbadger-generate` | `ghcr.io/srj-bank-example/srj-postgres-pgbadger:14.0` | `alpine:3.25.1` |
| `pghero` | `ankane/pghero:v4.1.1` | |
| `powa` | `powateam/powa-web:5.3.1` | |
| `pgtune` | `ghcr.io/srj-bank-example/srj-postgres-pgtune:0.1.0-b84749183c8d` | `node:24.24.0-alpine3.25`, `alpine:3.25.1` |
| `ferretdb` | `ferretdb/ferretdb:2.7.0` | |

## Ports and tools

PostgreSQL `127.0.0.1:5432`, pgAdmin `127.0.0.1:18083`, pgBadger `127.0.0.1:18082`, pgHero `127.0.0.1:18080`, PoWA `127.0.0.1:18081`, pgTune `127.0.0.1:18079`, FerretDB `127.0.0.1:27017`.

Roles: `postgres`, `dbuser_dba`, `dbuser_monitor`, `dbuser_repl`; passwords come from `.env` (local fallbacks in `.env.example`). Monitoring views live in schema `monitor`; `pg_duckdb` is isolated in database `analytics`. See `docs/extensions-report.md` and `postgres/extensions.tsv` for the full extension list and exclusions.

Generate an on-demand pgBadger report: `docker compose --profile pgbadger-generate run --rm pgbadger-generate`.

## Backups and restore

pgBackRest uses stanza `pg` and POSIX repository `/pg/backup` (named volume). Archive mode is on, a full backup runs on first start, retention comes from `.env`, and `monitor.run_pgbackrest_full_backup()` is scheduled daily at 03:00 UTC through pg_cron. Inspect with `docker compose exec postgres pgbackrest --stanza=pg info`. Restore overwrites data and must be performed deliberately with the stack stopped; prepare the backup volume and follow pgBackRest restore steps, then clear the initialization marker only when rebuilding an empty instance.

## Logs and CI

PostgreSQL writes bounded weekday-rotated JSON logs to `/pg/log`, shown by pgBadger. GitHub Actions runs `validate`, `build` (publishes GHCR images on `main`), and `smoke` (full-stack runtime verification). Local workstations do not need to build or pull images for verification. Use `docker compose down` to stop; `docker compose down -v` deletes all data volumes and requires explicit confirmation.
