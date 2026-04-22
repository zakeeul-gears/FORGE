# MySQL Schema Design

## Complete table template

```sql
CREATE TABLE orders (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id      BIGINT UNSIGNED NOT NULL,
  status       VARCHAR(30)     NOT NULL DEFAULT 'pending',
  total_cents  INT UNSIGNED    NOT NULL DEFAULT 0,
  notes        TEXT            NULL,
  confirmed_at DATETIME        NULL,
  created_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at   DATETIME        NULL,

  PRIMARY KEY (id),
  KEY idx_orders_user_id (user_id),
  KEY idx_orders_status (status),
  KEY idx_orders_deleted_at (deleted_at),
  CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT chk_orders_status CHECK (status IN ('pending','confirmed','shipped','cancelled'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

## Junction / pivot tables

```sql
CREATE TABLE order_tags (
  order_id BIGINT UNSIGNED NOT NULL,
  tag_id   BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (order_id, tag_id),
  KEY idx_order_tags_tag_id (tag_id),
  CONSTRAINT fk_ot_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_ot_tag   FOREIGN KEY (tag_id)   REFERENCES tags(id)   ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
```

---

# MySQL Indexing Strategy

## Index decision matrix

| Query pattern | Index needed |
|---|---|
| `WHERE col = ?` | Single-column index on `col` |
| `WHERE a = ? AND b = ?` | Composite index `(a, b)` |
| `WHERE a = ? ORDER BY b` | Composite index `(a, b)` |
| `ORDER BY col` (without WHERE) | Single-column index — only if small range |
| `WHERE col LIKE 'prefix%'` | B-tree index on `col` works |
| `WHERE col LIKE '%suffix'` | Full-text index or no index (full scan) |
| `JOIN t2 ON t1.id = t2.foreign_id` | Index on `t2.foreign_id` |
| Soft-delete queries with `deleted_at IS NULL` | Partial index or include in composite |

## Rules
- Index every foreign key column
- Composite indexes: put the highest-cardinality or most-selective column first
- Don't index columns with very low cardinality (e.g. boolean, 2-3 distinct values)
- Maximum ~5-6 indexes per table — each index slows writes
- Use `EXPLAIN` to verify index is used before shipping a query optimisation

## Full-text search (MySQL 5.6+ InnoDB)

```sql
ALTER TABLE products ADD FULLTEXT INDEX ft_products_name_desc (name, description);

-- Query
SELECT * FROM products
WHERE MATCH(name, description) AGAINST('wireless headphones' IN BOOLEAN MODE)
LIMIT 20;
```

---

# MySQL Query Patterns

## Safe parameterised patterns

```sql
-- Always: parameterised bindings
SELECT * FROM orders WHERE user_id = ? AND status = ? LIMIT ? OFFSET ?

-- Pagination (keyset, not OFFSET for large tables)
SELECT * FROM orders
WHERE user_id = ? AND id > ?   -- ? = last seen id
ORDER BY id ASC
LIMIT 20
```

## JSON columns (MySQL 5.7+)

```sql
-- Define
metadata JSON NULL

-- Query
SELECT * FROM orders WHERE JSON_EXTRACT(metadata, '$.source') = 'mobile'
-- Or with generated column + index:
ALTER TABLE orders ADD COLUMN source VARCHAR(30) GENERATED ALWAYS AS (metadata->>'$.source') STORED;
CREATE INDEX idx_orders_source ON orders (source);
```

## Transactions

```sql
START TRANSACTION;

UPDATE inventory SET quantity = quantity - ? WHERE product_id = ? AND quantity >= ?;
-- Check rows affected = 1 before continuing
INSERT INTO orders (user_id, status, total_cents) VALUES (?, 'pending', ?);

COMMIT;
-- On error: ROLLBACK;
```
