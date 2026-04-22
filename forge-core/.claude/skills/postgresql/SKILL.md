---
name: postgresql
description: >
  PostgreSQL-specific schema design, query patterns, indexing, and migration
  rules. Auto-loaded when PostgreSQL is detected in .env or docker-compose.
  Covers table design, constraints, partial indexes, JSONB, CTEs, window
  functions, full-text search, and query optimisation. Load when writing
  migrations, designing schema, writing raw queries, or reviewing database code.
---

# PostgreSQL Skill

This skill governs all PostgreSQL-specific decisions in the FORGE workflow.
Every schema change, migration, and raw query must follow these patterns.

## Check PostgreSQL version

```!
psql --version 2>/dev/null || grep -iE 'pgsql|postgres' .env 2>/dev/null | head -3
```

## Load additional resources when needed

- Schema design rules → read `resources/schema.md`
- Indexing strategy → read `resources/indexes.md`
- Advanced queries → read `resources/queries.md`
- Migrations → read `resources/migrations.md`

## Core conventions (always active)

### Data types — PostgreSQL-idiomatic types
| Data | Type | Notes |
|---|---|---|
| Auto-increment IDs | `BIGSERIAL` | Or `GENERATED ALWAYS AS IDENTITY` |
| Foreign keys | `BIGINT` | Match PK type |
| Money | `INTEGER` (cents) or `NUMERIC(10,2)` | Never `FLOAT` or `REAL` |
| Status | `VARCHAR(30)` with CHECK or custom `ENUM` type | PG ENUMs are easier to manage than MySQL |
| Timestamps | `TIMESTAMPTZ` | Always timezone-aware |
| Soft delete | `deleted_at TIMESTAMPTZ NULL` | |
| Boolean | `BOOLEAN` | Native boolean — not integer |
| UUID | `UUID` | Use `gen_random_uuid()` (PG 13+) |
| JSON | `JSONB` | Not `JSON` — JSONB is indexed, stored binary |
| Arrays | `INTEGER[]`, `TEXT[]` | Native array support |
| Full-text | `TSVECTOR` | With `GIN` index |
| IP addresses | `INET` or `CIDR` | Native IP type |

### Table design rules
- PK: `BIGSERIAL PRIMARY KEY` or `id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY`
- Always include `created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()`
- Always include `updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()`
- Add trigger or application logic to update `updated_at`
- Soft delete: `deleted_at TIMESTAMPTZ NULL`
- Table and column names: `snake_case`
- Use `NOT NULL` by default; add `NULL` only when semantically meaningful

### Schemas (namespacing)
Group related tables under a schema:
```sql
CREATE SCHEMA IF NOT EXISTS orders;
SET search_path TO orders, public;
```

### Forbidden patterns (FORGE review will block)
- `FLOAT` or `REAL` for money
- `JSON` column instead of `JSONB`
- `SELECT *` in application code
- Missing index on FK columns
- `OFFSET` for deep pagination on large tables (use keyset)
- String concatenation in queries with user input
- `TIMESTAMP WITHOUT TIME ZONE` (use `TIMESTAMPTZ`)
- `SERIAL` for new tables (use `GENERATED ALWAYS AS IDENTITY`)

### Constraints — always declare
```sql
-- Use named constraints for clear error messages
CONSTRAINT chk_orders_status   CHECK (status IN ('pending','confirmed','shipped')),
CONSTRAINT chk_orders_positive CHECK (total_cents >= 0),
CONSTRAINT uq_users_email      UNIQUE (email)
```
