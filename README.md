# Ghostfolio

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/ghostfolio-2?utm_campaign=ghostfolio)

![Ghostfolio dashboard — upstream screenshot](assets/screenshot.png)

Screenshot: upstream's own dashboard screenshot (ghostfolio/ghostfolio, AGPL-3.0), showing the portfolio overview with holdings and performance.

Ghostfolio is an open-source wealth management platform for tracking stocks, ETFs, cryptocurrencies, bonds, and cash across every broker and exchange in one private dashboard — net worth, performance attribution, dividends, and risk, with your transaction history staying in your own database. One click deploys the official image (ghostfolio/ghostfolio v3.100.0, AGPL-3.0) with a PostgreSQL 16 companion and a Redis 8 companion. Market prices come from Yahoo Finance by default (no API key needed); the deploy form has two generated fields — an access-token salt and a JWT secret — and nothing else to fill in.

## Source Repository

[https://github.com/INAPP-Mobile/ghostfolio](https://github.com/INAPP-Mobile/ghostfolio)

## Deploy and Host

Three services, one repo: `ghostfolio` (Angular client + NestJS API in one container, port 3333), `postgres` (PostgreSQL 16, data on a Railway volume), and `redis` (Redis 8, cache + BullMQ job queues). The app container runs Prisma migrations and seed on every boot, then serves the UI and API. Railway's injected `PORT` is honored natively (upstream reads `PORT`, default 3333), and the healthcheck is `/api/v1/health` (unauthenticated, 200 when Postgres and Redis are both healthy).

## Why Deploy

- **Zero-fuss start:** no setup wizard, no email step — click Get Started on first visit, save the one-time security token, and you are the admin. Public sign-ups can be closed afterwards in Settings → Self-Hosting.
- **Real portfolio tracking:** 50,000+ stars, a decade of development — accounts, activities, dividends, liabilities, budgets, and a REST API, with prices from Yahoo Finance, CoinGecko, and Alpha Vantage.
- **Always-on by design:** the app, Postgres, and Redis run continuously, so scheduled market-data refreshes and snapshots happen without a second deploy; every holding and transaction survives redeploys in Postgres.
- **Private by default:** holdings never leave infrastructure you control; Ghostfolio only fetches public market data and never moves money or touches broker credentials.

## Common Use Cases

- Replace Sharesight, Mint, or a spreadsheet with a private net-worth dashboard across brokers, banks, and wallets.
- Track dividends, fees, and performance per account, asset, and tag — and export everything as CSV or JSON.
- Feed a budgeting app or a personal dashboard from Ghostfolio's full REST API.
- Watch a watchlist of symbols with daily price history, without handing holdings to a third-party tracker.

## Configuration

Template variables (the deploy form — both generated):

| Variable | Default | What it does |
|---|---|---|
| `ACCESS_TOKEN_SALT` | `${{secret(32)}}` | Random salt for Ghostfolio API access tokens. Generated once — changing it invalidates every account's token. |
| `JWT_SECRET_KEY` | `${{secret(32)}}` | Signing key for session tokens. Generated once — it must stay stable across redeploys or sessions break. |
| `API_KEY_COINGECKO_DEMO` | _(empty, optional)_ | Optional CoinGecko demo API key; lifts the 365-day crypto history limit. Leave empty — Yahoo Finance covers stocks and ETFs by default. |

Auto-wired from the companion services (not on the form):

| Variable | Value | What it does |
|---|---|---|
| `POSTGRES_HOST` | `${{postgres.RAILWAY_PRIVATE_DOMAIN}}` | Postgres host over the private network. |
| `POSTGRES_PASSWORD` | `${{postgres.POSTGRES_PASSWORD}}` | Postgres password (generated `${{secret(32)}}` on the postgres service). |
| `REDIS_HOST` | `${{redis.RAILWAY_PRIVATE_DOMAIN}}` | Redis host over the private network. |

Baked into the wrapper image (not on the form):

| Variable | Value | What it does |
|---|---|---|
| `POSTGRES_USER` / `POSTGRES_DB` | `ghostfolio` | Postgres companion credentials (password is the generated `POSTGRES_PASSWORD`). |
| `POSTGRES_PORT` / `REDIS_PORT` | `5432` / `6379` | Companion ports. |
| `TRUST_PROXY` | `true` | Railway terminates TLS at the edge, so rate limits key on the real client IP. |
| `HOST` | `0.0.0.0` | Bind address. |

Derived at boot by `entrypoint.sh` (never set by hand):

| Variable | Source | What it does |
|---|---|---|
| `ROOT_URL` | live `RAILWAY_PUBLIC_DOMAIN` | Public URL for links, OIDC callbacks, and the MCP hostname check. |
| `DATABASE_URL` | `POSTGRES_HOST` + `POSTGRES_PASSWORD` | Prisma connection string, composed in shell (Railway only auto-generates `DATABASE_URL` for managed databases, not image-wrapped companions). |

Other upstream variables you can add after deploy: `API_KEY_COINGECKO_PRO`, `API_KEY_ALPHAVANTAGE`, `API_KEY_FINANCIAL_MODELING_PREP`, `API_KEY_EODHD`, `API_KEY_FMP` (market-data providers), `ENABLE_FEATURE_...` flags, and OIDC settings — see the [upstream self-hosting docs](https://ghostfol.io/en/faq/self-hosting).

### Deployment Dependencies

- Runtime: Ghostfolio v3.100.0 (Node 22, NestJS + Angular) + PostgreSQL 16 + Redis 8
- Plan: Hobby; three services
- Port: Railway's injected `PORT`, honored natively (default 3333)
- Persistence: one Railway volume at `/var/lib/postgresql/data` (Postgres data) and one at `/data` (Redis append-only file); the app service is stateless
- Healthcheck: `/api/v1/health` (unauthenticated, 200); the app is ready when Postgres and Redis both answer
