FROM docker.io/composer:2.11 AS vendor
COPY composer.json composer.lock /app/
WORKDIR /app
RUN composer install --no-progress

FROM docker.io/php:8.6-alpine3.25
# Upgrade Alpine packages so security fixes land before the base image is rebuilt with them
RUN apk upgrade --no-cache
COPY --from=vendor /app/vendor /app/vendor
ENV PATH=/app/vendor/bin:${PATH}
WORKDIR /work
# nobody:nogroup
USER 65534:65534
ARG SOURCE_COMMIT
# Only CI passes BUILD_DATE; local builds leave it empty so an unchanged build keeps its image ID
ARG BUILD_DATE
LABEL org.opencontainers.image.revision=$SOURCE_COMMIT \
  org.opencontainers.image.created=$BUILD_DATE
ENTRYPOINT ["phpcs"]
