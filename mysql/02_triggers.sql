-- Business rules enforced inside the database: no client can bypass them.
DELIMITER $$

DROP TRIGGER IF EXISTS trg_products_bi $$
CREATE TRIGGER trg_products_bi BEFORE INSERT ON products FOR EACH ROW
BEGIN
    SET NEW.sku = UPPER(TRIM(NEW.sku));
    IF NEW.stock < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'stock cannot be negative';
    END IF;
END $$

DROP TRIGGER IF EXISTS trg_products_ai $$
CREATE TRIGGER trg_products_ai AFTER INSERT ON products FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, op, row_id, new_data)
    VALUES ('products', 'INSERT', NEW.id, JSON_OBJECT('sku', NEW.sku, 'name', NEW.name, 'stock', NEW.stock, 'price_cents', NEW.price_cents));
END $$

DROP TRIGGER IF EXISTS trg_products_bu $$
CREATE TRIGGER trg_products_bu BEFORE UPDATE ON products FOR EACH ROW
BEGIN
    IF NEW.stock < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'stock cannot be negative';
    END IF;
    IF NEW.sku <> OLD.sku THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'sku is immutable';
    END IF;
END $$

DROP TRIGGER IF EXISTS trg_products_au $$
CREATE TRIGGER trg_products_au AFTER UPDATE ON products FOR EACH ROW
BEGIN
    IF NEW.stock <> OLD.stock THEN
        -- @movement_reason is set by the application inside the same transaction.
        INSERT INTO stock_movements (product_id, delta, stock_after, reason)
        VALUES (NEW.id, NEW.stock - OLD.stock, NEW.stock, COALESCE(@movement_reason, 'adjustment'));
    END IF;
    INSERT INTO audit_log (table_name, op, row_id, old_data, new_data)
    VALUES ('products', 'UPDATE', NEW.id,
            JSON_OBJECT('name', OLD.name, 'stock', OLD.stock, 'price_cents', OLD.price_cents),
            JSON_OBJECT('name', NEW.name, 'stock', NEW.stock, 'price_cents', NEW.price_cents));
END $$

DROP TRIGGER IF EXISTS trg_products_ad $$
CREATE TRIGGER trg_products_ad AFTER DELETE ON products FOR EACH ROW
BEGIN
    INSERT INTO audit_log (table_name, op, row_id, old_data)
    VALUES ('products', 'DELETE', OLD.id, JSON_OBJECT('sku', OLD.sku, 'name', OLD.name, 'stock', OLD.stock));
END $$

DELIMITER ;
