# PostgreSQL Schema Design

## Complete table template

```sql
CREATE TABLE orders (
  id           BIGINT          GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id      BIGINT          NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  status       VARCHAR(30)     NOT NULL DEFAULT 'pending',
  total_cents  INTEGER         NOT NULL DEFAULT 0 CHECK (total_cents >= 0),
  notes        TEXT,
  confirmed_at TIMESTAMPTZ,
  created_at   TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  updated_at   TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  deleted_at   TIMESTAMPTZ,

  CONSTRAINT chk_orders_status CHECK (status IN ('pending','confirmed','shipped','cancelled'))
);

-- Indexes
CREATE INDEX idx_orders_user_id   ON orders (user_id);
CREATE INDEX idx_orders_status    ON orders (status);
CREATE INDEX idx_orders_deleted_at ON orders (deleted_at) WHERE deleted_at IS NOT NULL;

-- Partial index for active orders only (most queries filter on deleted_at IS NULL)
CREATE INDEX idx_orders_active ON orders (user_id, created_at DESC)
  WHERE deleted_at IS NULL;

-- Auto-update trigger
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN NEW.updated_at = NOW(); RETURN NEW; END;
$$;

CREATE TRIGGER trg_orders_updated_at
  BEFORE UPDATE ON orders
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();
```

---

# PostgreSQL Indexing Strategy

## Index types

| Use case | Index type |
|---|---|
| Equality / range on single column | `BTREE` (default) |
| `JSONB` field queries | `GIN` on the column |
| Full-text search | `GIN` on `TSVECTOR` column |
| Array contains operator `@>` | `GIN` on array column |
| Fuzzy string search (`LIKE '%x%'`) | `GIN` with `pg_trgm` extension |
| Geospatial | `GIST` |

## Partial indexes — PostgreSQL's superpower
```sql
-- Only index active (non-deleted) rows
CREATE INDEX idx_users_active_email ON users (email) WHERE deleted_at IS NULL;

-- Only index unprocessed jobs
CREATE INDEX idx_jobs_pending ON jobs (created_at) WHERE processed_at IS NULL;
```

Partial indexes are smaller and faster. Use them for common filtered queries.

---

# PostgreSQL Advanced Query Patterns

## CTEs (Common Table Expressions)
```sql
WITH monthly_totals AS (
  SELECT
    DATE_TRUNC('month', created_at) AS month,
    SUM(total_cents)                AS total
  FROM orders
  WHERE deleted_at IS NULL
  GROUP BY 1
),
ranked AS (
  SELECT *, RANK() OVER (ORDER BY total DESC) AS rank
  FROM monthly_totals
)
SELECT * FROM ranked WHERE rank <= 3;
```

## Window functions
```sql
SELECT
  id,
  user_id,
  total_cents,
  SUM(total_cents)  OVER (PARTITION BY user_id) AS user_lifetime_value,
  ROW_NUMBER()      OVER (PARTITION BY user_id ORDER BY created_at DESC) AS order_num
FROM orders
WHERE deleted_at IS NULL;
```

## JSONB patterns
```sql
-- Query nested JSONB
SELECT * FROM orders WHERE metadata @> '{"source": "mobile"}';

-- Index for JSONB queries
CREATE INDEX idx_orders_metadata ON orders USING GIN (metadata);

-- Extract to generated column + index for common fields
ALTER TABLE orders
  ADD COLUMN source TEXT GENERATED ALWAYS AS (metadata->>'source') STORED;
CREATE INDEX idx_orders_source ON orders (source);
```

## Full-text search
```sql
-- Add tsvector column
ALTER TABLE products ADD COLUMN search_vector TSVECTOR
  GENERATED ALWAYS AS (
    to_tsvector('english', coalesce(name,'') || ' ' || coalesce(description,''))
  ) STORED;

CREATE INDEX idx_products_search ON products USING GIN (search_vector);

-- Query
SELECT * FROM products
WHERE search_vector @@ plainto_tsquery('english', 'wireless headphones')
ORDER BY ts_rank(search_vector, plainto_tsquery('english', 'wireless headphones')) DESC
LIMIT 20;
```

## Keyset pagination (NOT OFFSET for large tables)
```sql
-- Page 1
SELECT * FROM orders WHERE deleted_at IS NULL ORDER BY id DESC LIMIT 20;

-- Subsequent pages (pass last seen id)
SELECT * FROM orders
WHERE deleted_at IS NULL AND id < $last_seen_id
ORDER BY id DESC
LIMIT 20;
```

## UPSERT
```sql
INSERT INTO user_settings (user_id, key, value)
VALUES ($1, $2, $3)
ON CONFLICT (user_id, key)
DO UPDATE SET value = EXCLUDED.value, updated_at = NOW();
```
