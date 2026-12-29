ALTER ROLE postgres PASSWORD :'postgres_password';
SELECT format('CREATE ROLE dbuser_dba LOGIN CREATEDB CREATEROLE INHERIT PASSWORD %L', :'dba_password')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dbuser_dba') \gexec
SELECT format('CREATE ROLE dbuser_monitor LOGIN INHERIT PASSWORD %L', :'monitor_password')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dbuser_monitor') \gexec
SELECT format('CREATE ROLE dbuser_repl LOGIN REPLICATION INHERIT PASSWORD %L', :'repl_password')
WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'dbuser_repl') \gexec
ALTER ROLE dbuser_dba LOGIN CREATEDB CREATEROLE INHERIT PASSWORD :'dba_password';
ALTER ROLE dbuser_monitor LOGIN INHERIT PASSWORD :'monitor_password';
ALTER ROLE dbuser_repl LOGIN REPLICATION INHERIT PASSWORD :'repl_password';
GRANT pg_monitor, pg_read_all_stats, pg_read_all_settings, pg_signal_backend TO dbuser_monitor;
ALTER ROLE dbuser_dba SET search_path = "$user", public, monitor, partman;
ALTER ROLE dbuser_monitor SET search_path = "$user", public, monitor;
ALTER ROLE postgres IN DATABASE postgres SET search_path = "$user", public, monitor;
