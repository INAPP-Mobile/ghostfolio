#!/bin/sh
# Ghostfolio on Railway.
#
# - Derives ROOT_URL from the live RAILWAY_PUBLIC_DOMAIN on every boot.
#   Never bake a ${{RAILWAY_PUBLIC_DOMAIN}} template expression — it
#   resolves to a bare host on first deploy, before any domain exists.
# - Composes DATABASE_URL in shell from single-ref variables
#   (POSTGRES_HOST + POSTGRES_PASSWORD). Railway auto-generates
#   DATABASE_URL only for managed database services, not for an
#   image-wrapped companion (proven 2026-11-21, Huginn).
# - Hands off to the upstream entrypoint, which runs Prisma migrations +
#   seed and starts the server.
set -e

if [ -n "${RAILWAY_PUBLIC_DOMAIN:-}" ]; then
  export ROOT_URL="https://${RAILWAY_PUBLIC_DOMAIN}"
fi

if [ -z "${DATABASE_URL:-}" ]; then
  export DATABASE_URL="postgresql://${POSTGRES_USER:-ghostfolio}:${POSTGRES_PASSWORD}@${POSTGRES_HOST:-postgres}:${POSTGRES_PORT:-5432}/${POSTGRES_DB:-ghostfolio}"
fi

echo "[ghostfolio] domain=${RAILWAY_PUBLIC_DOMAIN:-unset} db_host=${POSTGRES_HOST:-unset} redis_host=${REDIS_HOST:-unset}"

exec /ghostfolio/entrypoint.sh
