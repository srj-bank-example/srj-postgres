# Extension and tool report

PG 18.7 is used because PG 19 lacks official TimescaleDB, Apache AGE, pg_search and pgvectorscale support in this repository policy. Heavy ML, GPU, model-serving, JVM, R, chemistry, kernel/fork-only, dead/demo and conflicting heavy packages are excluded.

## Installed extensions and preloaded modules

| Extension/module | Package | Version | Database | Schema | Preload | Purpose |
| --- | --- | --- | --- | --- | --- | --- |
| `(preload) pg_documentdb_core` | `postgresql-18-documentdb` | `1.3-1PGSTY~trixie` | `postgres` | `default` | `3` | DocumentDB core preload library |
| `citus` | `postgresql-18-citus` | `15.0.0-1PGSTY~trixie` | `postgres` | `default` | `1` | Distributed PostgreSQL extension |
| `timescaledb` | `postgresql-18-timescaledb-tsl` | `2.32.3-1PGSTY~trixie` | `postgres` | `default` | `2` | Time-series tables and hypertables |
| `pg_cron` | `postgresql-18-cron` | `1.6.8-2.pgdg13+1` | `postgres` | `default` | `5` | Database job scheduler |
| `pgaudit` | `postgresql-18-pgaudit` | `18.1-1.pgdg13+1` | `postgres` | `default` | `6` | Session and object audit logging |
| `pg_stat_statements` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `monitor` | `7` | SQL statement statistics |
| `pg_stat_kcache` | `postgresql-18-pg-stat-kcache` | `2.3.2-2.pgdg13+1` | `postgres` | `monitor` | `8` | Kernel resource statistics per query |
| `pg_wait_sampling` | `postgresql-18-pg-wait-sampling` | `1.1.11-2.pgdg13+1` | `postgres` | `monitor` | `9` | Wait event sampling |
| `pg_qualstats` | `postgresql-18-pg-qualstats` | `2.1.4-2.pgdg13+1` | `postgres` | `monitor` | `10` | Predicate statistics |
| `pg_stat_monitor` | `postgresql-18-pg-stat-monitor` | `2.4.1-1PGSTY~trixie` | `postgres` | `monitor` | `11` | Enhanced query statistics |
| `pg_track_settings` | `postgresql-18-pg-track-settings` | `2.1.2-6.pgdg13+1` | `postgres` | `monitor` | `0` | Configuration change tracking |
| `pg_hint_plan` | `postgresql-18-pg-hint-plan` | `1.8.1-2.pgdg13+1` | `postgres` | `default` | `12` | Plan hints through comments |
| `pg_search` | `postgresql-18-pg-search` | `0.28.4-1PGSTY~trixie` | `postgres` | `default` | `13` | BM25 full text search |
| `pg_duckdb` | `postgresql-18-pg-duckdb` | `1.2.3-1PGSTY~trixie` | `analytics` | `default` | `14` | DuckDB analytics engine |
| `pg_net` | `postgresql-18-pg-net` | `0.20.5-1PGSTY~trixie` | `postgres` | `default` | `15` | Asynchronous HTTP client |
| `pg_squeeze` | `postgresql-18-squeeze` | `1.9.6-1.pgdg13+1` | `postgres` | `default` | `16` | Online table rewrite without locks |
| `credcheck` | `postgresql-18-credcheck` | `6.0-2.pgdg13+1` | `postgres` | `default` | `17` | Password and authentication policy checks |
| `(preload) auto_explain` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `18` | Slow query execution plan logging |
| `powa` | `postgresql-18-powa` | `5.3.0-2.pgdg13+1` | `postgres` | `monitor` | `0` | PoWA workload statistics |
| `btree_gist` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | GiST operator classes for scalar types |
| `btree_gin` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | GIN operator classes for scalar types |
| `pg_trgm` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Trigram text similarity |
| `hstore` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Key value data type |
| `citext` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Case insensitive text type |
| `pgcrypto` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Cryptographic functions |
| `uuid-ossp` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | UUID generation |
| `pg_prewarm` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Buffer cache prewarming |
| `pageinspect` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Low level page inspection |
| `pgstattuple` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Tuple level statistics |
| `pg_buffercache` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Shared buffer inspection |
| `pg_visibility` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Visibility map inspection |
| `pg_freespacemap` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Free space map inspection |
| `pg_surgery` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Tuple repair functions |
| `tablefunc` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Table returning functions |
| `tcn` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Triggered change notifications |
| `unaccent` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Accent insensitive text search |
| `xml2` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | XPath and XSLT helpers |
| `adminpack` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Administrative support functions |
| `amcheck` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Index consistency checks |
| `dblink` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Cross database connections |
| `file_fdw` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Foreign tables over server files |
| `postgres_fdw` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Foreign tables over PostgreSQL |
| `sslinfo` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | TLS connection information |
| `cube` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Multidimensional cube type |
| `fuzzystrmatch` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | String similarity functions |
| `intarray` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Integer array functions |
| `dict_int` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Integer text search dictionary |
| `earthdistance` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Great circle earth distances |
| `lo` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Large object management |
| `ltree` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Hierarchical tree labels |
| `bloom` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Bloom filter index |
| `pg_walinspect` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | WAL inspection functions |
| `tsm_system_rows` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Row count tablesample method |
| `tsm_system_time` | `postgresql-18` | `18.7-1.pgdg13+5` | `postgres` | `default` | `0` | Time limit tablesample method |
| `pg_repack` | `postgresql-18-repack` | `1.5.3-3.pgdg13+1` | `postgres` | `default` | `0` | Online table and index repacking |
| `hypopg` | `postgresql-18-hypopg` | `1.4.6-1.pgdg13+1` | `postgres` | `default` | `0` | Hypothetical indexes |
| `pgtap` | `postgresql-18-pgtap` | `1.3.4-2.pgdg13+1` | `postgres` | `default` | `0` | Database unit testing |
| `pg_profile` | `postgresql-18-pg-profile` | `4.16-1PGSTY~trixie` | `postgres` | `default` | `0` | Workload profile reports |
| `pg_partman` | `postgresql-18-partman` | `5.5.1-1.pgdg13+1` | `postgres` | `partman` | `0` | Partition management |
| `pg_ivm` | `postgresql-18-pg-ivm` | `1.17-2.pgdg13+1` | `postgres` | `default` | `0` | Incremental view maintenance |
| `postgis` | `postgresql-18-postgis-3` | `3.7.1+dfsg-1.pgdg13+1` | `postgres` | `default` | `0` | Geospatial types and functions |
| `vector` | `postgresql-18-pgvector` | `1.0.0-1.pgdg13+1` | `postgres` | `default` | `0` | Vector similarity search |
| `vectorscale` | `postgresql-18-pgvectorscale` | `0.9.1-1PGSTY~trixie` | `postgres` | `default` | `0` | DiskANN vector indexes |
| `pgroonga` | `postgresql-18-pgroonga` | `4.1.1-2PGSTY~trixie` | `postgres` | `default` | `0` | Full text search for all languages |
| `age` | `postgresql-18-age` | `1.8.0-1PGSTY~trixie` | `postgres` | `default` | `0` | Graph database queries |
| `pg_graphql` | `postgresql-18-pg-graphql` | `1.6.3-2PGSTY~trixie` | `postgres` | `default` | `0` | GraphQL API over SQL |
| `pg_bigm` | `postgresql-18-pg-bigm` | `1.2-20261118PGSTY~trixie` | `postgres` | `default` | `0` | Bigram full text indexing |
| `pg_jsonschema` | `postgresql-18-pg-jsonschema` | `0.3.4-4PGSTY~trixie` | `postgres` | `default` | `0` | JSON schema validation |
| `plv8` | `postgresql-18-plv8` | `3.2.5-2PGSTY~trixie` | `postgres` | `default` | `0` | JavaScript procedural language |
| `pg_smtp_client` | `postgresql-18-pg-smtp-client` | `0.2.1-4PGSTY~trixie` | `postgres` | `default` | `0` | SMTP email sending |
| `timescaledb_toolkit` | `postgresql-18-timescaledb-toolkit` | `1.30.0-1PGSTY~trixie` | `postgres` | `default` | `0` | Hyperfunctions for time series |
| `rum` | `postgresql-18-rum` | `1.3.15-2.pgdg13+1` | `postgres` | `default` | `0` | RUM index access method |
| `set_user` | `postgresql-18-set-user` | `4.3.0-2.pgdg13+1` | `postgres` | `default` | `0` | Controlled role switching |
| `hll` | `postgresql-18-hll` | `2.21-2.pgdg13+1` | `postgres` | `default` | `0` | HyperLogLog cardinality |
| `roaringbitmap` | `postgresql-18-roaringbitmap` | `1.3.0-1.pgdg13+1` | `postgres` | `default` | `0` | Compressed bitmap indexes |
| `tdigest` | `postgresql-18-tdigest` | `1.4.7-2.pgdg13+1` | `postgres` | `default` | `0` | Quantile aggregates |
| `topn` | `postgresql-18-topn` | `2.7.1-1PGSTY~trixie` | `postgres` | `default` | `0` | Top N aggregates |
| `pgmq` | `postgresql-18-pgmq` | `1.13.2-1PGSTY~trixie` | `postgres` | `default` | `0` | PostgreSQL message queue |
| `documentdb` | `postgresql-18-documentdb` | `1.3-1PGSTY~trixie` | `postgres` | `default` | `4` | MongoDB compatible document database |

## Excluded notable items

| Item | Reason |
| --- | --- |
| `passwordcheck` | Excluded: no loadable module package for PG 18 in metadata; absent from manifest. |
| `pgMonitor` | Replaced by built-in monitor schema views, PoWA, pgHero and pg_stat_statements; v5.3.0 has no standalone PG18 SQL setup. |
| `pg_ducklake`, `duckdb_fdw` | Conflict with isolated `pg_duckdb` analytics database. |
| `pljava`, `plr`, `pg4ml`, `pgml`, `madlib`, `rdkit` | Heavy R/JVM/ML/chemistry runtime stacks unsuitable for local development. |
| `OrioleDB` and kernel/fork-only items | Require custom kernels or forks. |
| PG 19 | Missing official functional support for key extensions; using PG 18.7 instead. |

Tools: pgAdmin 9.20.0, pgBackRest 2.60.2, pgBadger 14.0, pgHero v4.1.1, PoWA web 5.3.1, pgTune commit b84749183c8d, FerretDB 2.7.0, DocumentDB 1.3.
