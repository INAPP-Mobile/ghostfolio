# Ghostfolio v3.100.0 wrapper for Railway (one-click template).
#
# Upstream: ghostfolio/ghostfolio, AGPL-3.0. The official image
# (docker.io/ghostfolio/ghostfolio) runs the Angular client + NestJS API
# in one container on port 3333 and runs Prisma migrations + seed on
# every boot via /ghostfolio/entrypoint.sh. The template ships three
# services from this repo: ghostfolio (web), postgres (PostgreSQL 16
# companion) and redis (Redis 8 companion, cache + BullMQ queues).
#
# Pin: manifest-list digest for the 3.100.0 tag (released 2026-11-19;
# amd64 manifest sha256:f5ad4909a82e55580ba582c2f5f5abeef002a27e9b8303362631f756895c61b2).
# Digest-only FROM (no tag) — Railpack 0.43.0 fails to detect a Dockerfile
# whose FROM carries both a tag and a digest (proven 2026-11-05, TimeTagger).
#
# What the wrapper adds over the stock image:
# - ROOT_URL derived at boot from the live RAILWAY_PUBLIC_DOMAIN (links,
#   OIDC callbacks, MCP hostname check). Never bake a
#   ${{RAILWAY_PUBLIC_DOMAIN}} template expression — it resolves to a
#   bare host on first deploy, before any domain exists (same shape as
#   the 2026-10-29 Spliit lesson).
# - DATABASE_URL composed in SHELL from single-ref variables
#   (POSTGRES_HOST + POSTGRES_PASSWORD): Railway auto-generates
#   DATABASE_URL only for managed database services, NOT for an
#   image-wrapped companion — ${{postgres.DATABASE_URL}} would resolve
#   EMPTY (proven 2026-11-21, Huginn). Never compose several ${{...}}
#   refs inside one variable VALUE (unreliable); single refs are reliable.
# - TRUST_PROXY=true baked: Railway terminates TLS at the edge, so rate
#   limits must key on the real client IP.
# - PORT is honored natively: main.ts reads configService PORT (default
#   3333) and listens on 0.0.0.0:$PORT. No remap needed.
# - The image already runs as USER node and ships curl; the app service
#   is stateless (all state lives in Postgres), so no volume is attached
#   and no root user is needed at runtime. Build steps run as root only
#   to install the wrapper entrypoint.
FROM ghostfolio/ghostfolio@sha256:1bc2ff4740410dd2c3bdde95738268f4c619cf4eeec491e3967bec18c95130b1

USER root

ENV TRUST_PROXY=true \
    HOST=0.0.0.0 \
    POSTGRES_USER=ghostfolio \
    POSTGRES_DB=ghostfolio \
    POSTGRES_PORT=5432 \
    REDIS_PORT=6379

COPY entrypoint.sh /ghostfolio/railway-entrypoint.sh
RUN chmod +x /ghostfolio/railway-entrypoint.sh

EXPOSE 3333

USER node

CMD ["/ghostfolio/railway-entrypoint.sh"]

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/ghostfolio"
