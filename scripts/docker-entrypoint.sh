#!/bin/bash
# Docker entrypoint — runs migrations and seed, then starts the app
set -e

echo "[entrypoint] Starting Mini Commerce Backend..."

# Run migrations if enabled
if [ "${RUN_MIGRATIONS_ON_START:-false}" = "true" ]; then
    echo "[entrypoint] Running Alembic migrations..."
    alembic upgrade head
    echo "[entrypoint] Migrations complete."
fi

# Run seed script
echo "[entrypoint] Seeding database..."
python /scripts/seed.py || echo "[entrypoint] Seed skipped (may already be seeded)"

echo "[entrypoint] Starting Gunicorn..."
exec "$@"
