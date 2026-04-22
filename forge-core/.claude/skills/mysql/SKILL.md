---
name: mysql
description: >
  MySQL-specific schema design, query patterns, indexing strategy, and migration
  rules. Auto-loaded when MySQL/MariaDB is detected in .env or docker-compose.
  Covers table design, foreign keys, indexes, JSON columns, full-text search,
  and query optimisation. Load when writing migrations, designing schema,
  writing raw queries, or reviewing database code.
---

# MySQL Skill

This skill governs all MySQL-specific decisions in the FORGE workflow.
Every schema change, migration, and raw query must follow these patterns.

## Check MySQL version

```!
mysql --version 2>/dev/null || grep -iE 'mysql|mariadb' .env 2>/dev/null | head -3
```

## Load additional resources when needed

- Schema design rules → read `resources/schema.md`
- Indexing strategy → read `resources/indexes.md`
- Query patterns → read `resources/queries.md`
- Migrations → read `resources/migrations.md`

## Core conventions (always active)

### Data types — always use the right type
| Data | Type | Notes |
|---|---|---|
| IDs | `BIGINT UNSIGNED AUTO_INCREMENT` | Use for all PKs |
| Foreign keys | `BIGINT UNSIGNED` | Match PK type exactly |
| Money | `INT UNSIGNED` (cents) or `DECIMAL(10,2)` | Never FLOAT |
| Status/enum | `VARCHAR(30)` with CHECK | Not MySQL ENUM (hard to alter) |
| Timestamps | `DATETIME` | Store UTC always |
| Soft delete | `deleted_at DATETIME NULL` | Index it |
| Short strings | `VARCHAR(n)` | Set tight constraints |
| Long text | `TEXT` | Don't index large TEXT columns |
| Boolean | `TINYINT(1)` | `is_` prefix on column name |
| JSON | `JSON` column | MySQL 5.7.8+ / MariaDB 10.2+ |
| UUIDs | `CHAR(36)` or `BINARY(16)` | If using UUIDs as PK |

### Table design rules
- Every table must have a `BIGINT UNSIGNED AUTO_INCREMENT` primary key named `id`
- Every table must have `created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP`
- Every table must have `updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP`
- Use `deleted_at DATETIME NULL` for soft deletes (not a boolean)
- Table names: `snake_case` plural
- Column names: `snake_case`
- Foreign key columns: `{table_singular}_id` (e.g. `user_id`, `order_id`)

### Migration rules
- Never modify an existing migration that has been run in production
- Use `IF NOT EXISTS` / `IF EXISTS` in DDL where appropriate
- Always write the `down()` / rollback logic
- Large table alterations: use pt-online-schema-change or gh-ost note in migration

### Forbidden patterns (FORGE review will block these)
- `FLOAT` or `DOUBLE` for money values
- MySQL `ENUM` type (use VARCHAR with CHECK instead)
- `SELECT *` in application code
- Missing indexes on foreign key columns
- Queries without `LIMIT` on potentially large tables
- String concatenation in raw SQL with user input
- `NOT IN (subquery)` — use `NOT EXISTS` instead (handles NULLs correctly)
- Implicit type conversion in WHERE clauses

### Character set
Always specify:
```sql
CREATE TABLE orders (
  ...
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

Always use `utf8mb4` — never `utf8` (it's not real UTF-8 in MySQL).
