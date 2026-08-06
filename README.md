# Double-Entry Accounting System

A double-entry bookkeeping engine modeled on the GnuCash data model and the Norwegian standard chart of accounts (NS 4102), built with PostgreSQL, Redis, and MongoDB.

## Overview

This project implements a full accounting backend that enforces the double-entry principle (every transaction balances across debit and credit) directly at the database level, then layers two NoSQL services on top for caching and staging:

- **Relational core (PostgreSQL):** schema design, hierarchical chart of accounts, role-based access control, and ACID-safe transaction handling.
- **Redis caching service:** a FastAPI app that caches exchange rates to cut down on external API calls, with TTL-based invalidation.
- **MongoDB staging layer:** an ETL pipeline that stages semi-structured financial data before transforming and loading it into PostgreSQL.

## Features

- Normalized relational schema (3NF) for accounts, transactions, splits, currencies, and accounting periods
- Recursive CTE queries for hierarchical account trees
- Role-based access control (admin / auditor / accountant / read-only roles)
- Transaction handling with `BEGIN` / `COMMIT` / `ROLLBACK`, tested against concurrency scenarios (lost update, race conditions)
- Redis-backed cache-aside pattern for exchange rate lookups (cache hit/miss logic, TTL expiry)
- MongoDB-based staging area for raw API responses, decoupled from the transactional store
- Fully containerized with Docker Compose

## Tech Stack

| Layer | Technology |
|---|---|
| Relational database | PostgreSQL 15 |
| Cache | Redis 7 |
| Document store | MongoDB 7 |
| API | FastAPI (Python 3.11) |
| Scheduling | APScheduler |
| Containerization | Docker / Docker Compose |

## Architecture

```
                     ┌──────────────────────┐
                     │   PostgreSQL (core)  │
                     │  accounts, ledgers,  │
                     │  transactions, ACID  │
                     └──────────┬───────────┘
                                │
        ┌───────────────────────┼───────────────────────┐
        │                       │                       │
┌───────▼────────┐     ┌────────▼────────┐     ┌────────▼────────┐
│  FastAPI app    │     │  Redis cache    │     │  MongoDB staging│
│  REST endpoints │◄───►│  exchange rates │     │  raw API data   │
│                 │     │  TTL = 1h       │     │  ETL pipeline   │
└─────────────────┘     └─────────────────┘     └─────────────────┘
```

## Project Structure

```
.
├── sql/                        # Schema, queries, transactions, RBAC
│   ├── 01_schema.sql
│   ├── 02_seed_data.sql
│   ├── 03_basic_queries.sql
│   ├── 04_recursive_cte.sql
│   ├── 05_business_tables.sql
│   ├── 06_roles_permissions.sql
│   ├── 07_transactions.sql
│   └── 08_rollback_demo.sql
├── currency-cache-service/     # Redis-backed FastAPI caching service
│   └── app/
├── mongo-staging-etl/          # MongoDB staging + ETL pipeline
│   └── app/
└── docker-compose.yml
```

## Getting Started

```bash
git clone https://github.com/<your-username>/<repo-name>.git
cd <repo-name>

# Start the currency cache service (PostgreSQL + Redis + FastAPI)
cd currency-cache-service
docker compose up -d

# Run the demo script
docker compose exec app python demo.py

# Explore the API docs
open http://localhost:8000/docs
```

## API Endpoints (currency cache service)

| Method | Endpoint | Description |
|---|---|---|
| `GET` | `/` | Health check |
| `GET` | `/kurs/{from}/{to}` | Get exchange rate (cached) |
| `GET` | `/kurs/{from}/{to}/frisk` | Force refresh from external API |
| `GET` | `/kurser` | List all cached rates |
| `GET` | `/statistikk/cache` | Cache hit/miss statistics |
| `GET` | `/historikk/{from}/{to}` | Rate history from PostgreSQL |

## License

CC0 1.0 — public domain. See [LICENSE](LICENSE).

---

*Originally built as a coursework project for a databases course, later cleaned up and published independently.*
