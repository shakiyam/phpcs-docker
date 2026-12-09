FROM docker.io/composer:2.11 AS vendor
COPY composer.json composer.lock /app/
WORKDIR /app
RUN composer install --no-progress

FROM docker.io/php:8.6-alpine3.25
# TODO: Remove package upgrades once base image includes busybox >= 1.37.0-r32, libxml2 >= 2.13.9-r3, and openssl >= 3.5.10-r0 (CVE-2026-86144, CVE-2026-107494, CVE-2026-124709, CVE-2026-140044)
RUN apk upgrade --no-cache busybox busybox-binsh libcrypto3 libssl3 libxml2 openssl ssl_client
COPY --from=vendor /app/vendor /app/vendor
ENV PATH=/app/vendor/bin:${PATH}
WORKDIR /work
# nobody:nogroup
USER 65534:65534
ARG SOURCE_COMMIT
LABEL org.opencontainers.image.revision=$SOURCE_COMMIT
ENTRYPOINT ["phpcs"]
