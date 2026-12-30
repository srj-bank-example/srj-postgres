# syntax=docker/dockerfile:1
FROM debian:13.8-slim AS runtime

LABEL org.opencontainers.image.source="https://github.com/srj-bank-example/srj-postgres"

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates \
      curl \
      gnupg \
      gosu \
      tzdata \
      util-linux \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

RUN install -d /etc/apt/keyrings /etc/postgresql-common \
    && curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc \
      | gpg --dearmor --yes -o /etc/apt/keyrings/pgdg.gpg \
    && curl -fsSL https://repo.pigsty.io/key \
      | gpg --dearmor --yes -o /etc/apt/keyrings/pigsty.gpg \
    && printf '%s\n' \
      'deb [signed-by=/etc/apt/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt trixie-pgdg main' \
      > /etc/apt/sources.list.d/pgdg.list \
    && printf '%s\n' \
      'deb [signed-by=/etc/apt/keyrings/pigsty.gpg] https://repo.pigsty.io/apt/pgsql/trixie trixie main' \
      > /etc/apt/sources.list.d/pigsty.list \
    && printf '%s\n' 'create_main_cluster = false' > /etc/postgresql-common/createcluster.conf

COPY base-packages.txt extensions.tsv /tmp/build/

RUN set -eu \
    && packages="$(cat /tmp/build/base-packages.txt; awk -F '\t' 'NR > 1 && $3 != "" { print $3 "=" $4 }' /tmp/build/extensions.tsv)" \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      $(printf '%s\n' "$packages" | sed '/^[[:space:]]*$/d' | sort -u) \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/* /tmp/build

RUN rm -rf /etc/postgresql/18/main /var/lib/postgresql/18/main \
    && install -d -o postgres -g postgres -m 0755 \
      /etc/postgresql/conf.d \
      /etc/pgbackrest \
      /docker-entrypoint-initdb.d \
      /pg/backup \
      /pg/log \
      /pg/log/pgBadger \
      /var/run/postgresql \
      /var/lib/postgresql/data \
      /var/log/pgbackrest \
      /usr/local/share/postgres

COPY --chmod=0644 postgresql.conf pg_hba.conf /etc/postgresql/
COPY --chmod=0600 pgbackrest.conf.template /etc/pgbackrest/pgbackrest.conf.template
COPY --chmod=0755 entrypoint.sh render-pgbackrest.sh generate-extensions-sql.sh /usr/local/bin/
COPY --chmod=0755 initdb/ /docker-entrypoint-initdb.d/
COPY --chmod=0644 extensions.tsv /usr/local/share/postgres/extensions.tsv
RUN chown -R postgres:postgres /etc/postgresql /etc/pgbackrest /docker-entrypoint-initdb.d /usr/local/share/postgres

ENV PATH="/usr/lib/postgresql/18/bin:${PATH}" \
    PGDATA=/var/lib/postgresql/data \
    PGBIN=/usr/lib/postgresql/18/bin

USER postgres
WORKDIR /var/lib/postgresql
EXPOSE 5432
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
