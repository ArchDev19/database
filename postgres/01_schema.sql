-- PostgreSQL 16 — same domain, idiomatic Postgres (identity, JSONB, CHECK, partial index)
CREATE TABLE IF NOT EXISTS products (
    id           INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sku          VARCHAR(32)  NOT NULL UNIQUE,
    name         VARCHAR(120) NOT NULL CHECK (length(trim(name)) > 0),
    stock        INT          NOT NULL DEFAULT 0 CHECK (stock >= 0),
    price_cents  INT          NOT NULL DEFAULT 0 CHECK (price_cents >= 0),
    created_at   TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at   TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- Partial index: purchasing only ever queries low stock.
CREATE INDEX IF NOT EXISTS idx_products_low_stock ON products (stock) WHERE stock <= 5;

CREATE TABLE IF NOT EXISTS audit_log (
    id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    table_name  TEXT        NOT NULL,
    op          TEXT        NOT NULL CHECK (op IN ('INSERT', 'UPDATE', 'DELETE')),
    row_id      BIGINT      NOT NULL,
    old_data    JSONB,
    new_data    JSONB,
    db_user     TEXT        NOT NULL DEFAULT current_user,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_audit_row ON audit_log (table_name, row_id);
