# syntax=docker/dockerfile:1
FROM alpine:3.25.1 AS build
ARG PGBADGER_VERSION=14.0
ARG PGBADGER_SHA256=C09EEF8A06E46C858E63E442B9D7B2219CFB79991C97D2A62F12CB29FFF91467
RUN apk add --no-cache --virtual .build-deps wget ca-certificates \
    && wget -qO /tmp/pgbadger.tar.gz "https://github.com/darold/pgbadger/archive/refs/tags/v${PGBADGER_VERSION}.tar.gz" \
    && echo "${PGBADGER_SHA256}  /tmp/pgbadger.tar.gz" | sha256sum -c - \
    && mkdir -p /out /tmp/src \
    && tar -xzf /tmp/pgbadger.tar.gz -C /tmp/src \
    && cp "/tmp/src/pgbadger-${PGBADGER_VERSION}/pgbadger" /out/pgbadger \
    && chmod 0755 /out/pgbadger && apk del .build-deps && rm -rf /tmp/*

FROM alpine:3.25.1 AS runtime
RUN apk add --no-cache nginx=1.30.9-r0 perl=5.44.0-r0 perl-json-xs=4.06-r0 perl-text-csv_xs=1.65-r0 \
    && addgroup -g 10001 -S pgbadger && adduser -u 10001 -S -G pgbadger -h /var/www/pgbadger pgbadger \
    && mkdir -p /var/www/pgbadger /tmp/nginx && chown -R pgbadger:pgbadger /var/www/pgbadger /tmp/nginx
COPY --from=build --chmod=0755 /out/pgbadger /usr/local/bin/pgbadger
COPY --chmod=0755 entrypoint.sh /usr/local/bin/pgbadger-entrypoint.sh
COPY --chmod=0644 nginx.conf /etc/nginx/pgbadger.conf
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["/usr/local/bin/pgbadger-entrypoint.sh"]
