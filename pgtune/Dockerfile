# syntax=docker/dockerfile:1
FROM node:24.24.0-alpine3.25 AS build
ARG PGTUNE_REPO=https://github.com/le0pard/pgtune.git
ARG PGTUNE_COMMIT=b84749183c8d067c504dfafd67dae1b31018566c
WORKDIR /src
RUN apk add --no-cache --virtual .build-deps git \
    && git init -q && git remote add origin "$PGTUNE_REPO" \
    && git fetch -q --depth 1 origin "$PGTUNE_COMMIT" \
    && git checkout -q --detach FETCH_HEAD && rm -rf .git \
    && corepack enable && yarn install --immutable && yarn build \
    && yarn cache clean && rm -rf /root/.cache /tmp/* && apk del .build-deps

FROM alpine:3.25.1 AS runtime
RUN apk add --no-cache busybox-extras=1.38.0-r13 \
    && addgroup -g 10001 -S pgtune && adduser -u 10001 -S -G pgtune pgtune \
    && mkdir -p /srv/about
COPY --from=build --chown=10001:10001 /src/dist/ /srv/
COPY --from=build --chown=10001:10001 /src/dist/about.html /srv/about/index.html
COPY --chmod=0644 httpd.conf /etc/httpd.conf
USER 10001:10001
EXPOSE 5173
CMD ["httpd", "-f", "-p", "5173", "-h", "/srv"]
