-- MySQL 8.x — inventory schema used by projects/php-inventory-api
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS products (
    id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    sku          VARCHAR(32)  NOT NULL,
    name         VARCHAR(120) NOT NULL,
    stock        INT          NOT NULL DEFAULT 0,
    price_cents  INT UNSIGNED NOT NULL DEFAULT 0,
    created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_products_sku UNIQUE (sku),
    CONSTRAINT ck_products_stock CHECK (stock >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS stock_movements (
    id          BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id  INT UNSIGNED NOT NULL,
    delta       INT          NOT NULL,
    stock_after INT          NOT NULL,
    reason      VARCHAR(20)  NOT NULL DEFAULT 'adjustment',
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_movements_product (product_id, created_at),
    CONSTRAINT fk_movements_product FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS audit_log (
    id          BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    table_name  VARCHAR(64) NOT NULL,
    op          ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    row_id      BIGINT      NOT NULL,
    old_data    JSON        NULL,
    new_data    JSON        NULL,
    created_at  TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_audit_row (table_name, row_id)
) ENGINE=InnoDB;

-- Low-stock report used by purchasing.
CREATE OR REPLACE VIEW v_low_stock AS
SELECT id, sku, name, stock FROM products WHERE stock <= 5 ORDER BY stock;
