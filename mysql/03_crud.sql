-- Reference CRUD (the API runs the same statements as prepared statements).

-- CREATE
INSERT INTO products (sku, name, stock, price_cents) VALUES
    ('kb-01', 'Mechanical keyboard', 8, 8900),
    ('HUB-1', 'USB-C hub', 2, 3550),
    ('AX1', 'Aether X1 headphones', 15, 24900);

-- READ (with pagination and the low-stock view)
SELECT id, sku, name, stock, price_cents FROM products ORDER BY id LIMIT 20 OFFSET 0;
SELECT * FROM v_low_stock;

-- UPDATE: a sale inside a transaction with a row lock (no overselling)
START TRANSACTION;
SELECT stock FROM products WHERE sku = 'HUB-1' FOR UPDATE;
SET @movement_reason = 'sale';
UPDATE products SET stock = stock - 1 WHERE sku = 'HUB-1';
COMMIT;

-- DELETE
DELETE FROM products WHERE sku = 'AX1';

-- What the triggers recorded
SELECT op, row_id, old_data, new_data, created_at FROM audit_log ORDER BY id;
SELECT product_id, delta, stock_after, reason FROM stock_movements ORDER BY id;
