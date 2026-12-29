CREATE SCHEMA IF NOT EXISTS monitor;
CREATE OR REPLACE VIEW monitor.top_queries AS
SELECT queryid, query, calls, total_exec_time, mean_exec_time, rows
FROM monitor.pg_stat_statements
ORDER BY total_exec_time DESC
LIMIT 100;
CREATE OR REPLACE VIEW monitor.blocking_locks AS
SELECT pid, usename, datname, state, wait_event_type, wait_event, query
FROM pg_stat_activity
WHERE wait_event_type = 'Lock';
CREATE OR REPLACE VIEW monitor.table_sizes AS
SELECT n.nspname AS schema_name, c.relname AS table_name,
       pg_total_relation_size(c.oid) AS total_bytes,
       pg_size_pretty(pg_total_relation_size(c.oid)) AS total_size
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE c.relkind IN ('r', 'p')
ORDER BY pg_total_relation_size(c.oid) DESC;
GRANT USAGE ON SCHEMA monitor TO dbuser_monitor;
GRANT SELECT ON monitor.top_queries, monitor.blocking_locks, monitor.table_sizes TO dbuser_monitor;
