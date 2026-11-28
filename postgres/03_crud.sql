-- CREATE (upsert: idempotent seeding)
INSERT INTO products (sku, name, stock, price_cents) VALUES
    ('KB-01', 'Mechanical keyboard', 8, 8900),
    ('HUB-1', 'USB-C hub', 2, 3550)
ON CONFLICT (sku) DO UPDATE SET name = EXCLUDED.name;

-- READ
SELECT id, sku, name, stock FROM products WHERE stock <= 5 ORDER BY stock;

-- UPDATE with RETURNING (one round-trip)
UPDATE products SET stock = stock - 1 WHERE sku = 'HUB-1' AND stock > 0 RETURNING id, stock;

-- DELETE
DELETE FROM products WHERE sku = 'KB-01' RETURNING id;

-- Audit trail written by fn_audit()
SELECT op, row_id, old_data ->> 'stock' AS old_stock, new_data ->> 'stock' AS new_stock, created_at
FROM audit_log ORDER BY id;
