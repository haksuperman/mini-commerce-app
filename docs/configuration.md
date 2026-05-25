# Configuration Reference

All configuration is done via environment variables (12-Factor App).
Copy `.env.example` to `.env` and override values as needed.

> ⚠️ Never commit `.env` files. They are in `.gitignore`.

---

## Application

| Variable | Default | Description |
|----------|---------|-------------|
| `APP_ENV` | `development` | Runtime environment (`development`, `staging`, `production`) |
| `APP_VERSION` | `0.1.0` | Application version string |
| `LOG_LEVEL` | `INFO` | Log level: `DEBUG`, `INFO`, `WARNING`, `ERROR`, `CRITICAL` |

---

## Security / JWT

| Variable | Default | Description |
|----------|---------|-------------|
| `JWT_SECRET_KEY` | `change-me-in-production` | **Change this in production!** HMAC signing secret |
| `JWT_ALGORITHM` | `HS256` | JWT signing algorithm |
| `JWT_ACCESS_TOKEN_EXPIRE_MINUTES` | `30` | Access token TTL in minutes |
| `JWT_REFRESH_TOKEN_EXPIRE_DAYS` | `7` | Refresh token TTL in days |

> ⚠️ If `JWT_SECRET_KEY` equals the default placeholder, the application logs a `WARN` on startup.

---

## Database (MySQL)

| Variable | Default | Description |
|----------|---------|-------------|
| `DATABASE_URL` | `mysql+asyncmy://minicommerce:localdev@localhost:3306/minicommerce` | Full async SQLAlchemy URL |
| `DB_POOL_SIZE` | `10` | SQLAlchemy connection pool size |
| `DB_MAX_OVERFLOW` | `20` | Max extra connections beyond pool_size |
| `DB_POOL_TIMEOUT` | `30` | Seconds to wait for a connection |

---

## Redis

| Variable | Default | Description |
|----------|---------|-------------|
| `REDIS_URL` | `redis://localhost:6379/0` | Redis connection URL |
| `REDIS_CART_TTL_SECONDS` | `604800` | Cart data TTL (default: 7 days) |

---

## CORS

| Variable | Default | Description |
|----------|---------|-------------|
| `ALLOWED_ORIGINS` | `http://localhost:3000` | Comma-separated list of allowed CORS origins |

Example: `ALLOWED_ORIGINS=http://localhost:3000,http://localhost:5173,https://myapp.com`

---

## Payment Mock

| Variable | Default | Description |
|----------|---------|-------------|
| `MOCK_PAYMENT_FAILURE_RATE` | `0.0` | Fraction of payments to fail (0.0 = always succeed, 1.0 = always fail) |

Useful for demos and testing error flows:
```bash
MOCK_PAYMENT_FAILURE_RATE=0.3  # 30% of payments will fail
```

---

## Migrations

| Variable | Default | Description |
|----------|---------|-------------|
| `RUN_MIGRATIONS_ON_START` | `false` | Run `alembic upgrade head` on startup |

In Docker Compose, this is set to `true` for the backend service so migrations run automatically.

---

## Docker Build Info

These are injected via Docker `ARG` and not typically set manually:

| Variable | Default | Description |
|----------|---------|-------------|
| `GIT_COMMIT` | `unknown` | Git commit SHA (set via Docker `--build-arg`) |
| `BUILD_TIME` | `unknown` | Build timestamp (set via Docker `--build-arg`) |

Visible at `GET /version`.

---

## Running Locally (without Docker)

```bash
cd backend
cp ../.env.example .env
# Edit .env with your local MySQL and Redis URLs

poetry install
poetry run alembic upgrade head
poetry run python ../scripts/seed.py
poetry run uvicorn app.main:app --reload --port 8000
```
