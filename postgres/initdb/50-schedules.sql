CREATE OR REPLACE FUNCTION monitor.run_pgbackrest_full_backup()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, pg_temp
AS $$
BEGIN
  COPY (SELECT 1) TO PROGRAM '/usr/bin/pgbackrest --stanza=pg --type=full backup';
END;
$$;
GRANT EXECUTE ON FUNCTION monitor.run_pgbackrest_full_backup() TO dbuser_dba;
SELECT cron.schedule('pgbackrest-full-backup', '0 3 * * *', $$SELECT monitor.run_pgbackrest_full_backup()$$);
