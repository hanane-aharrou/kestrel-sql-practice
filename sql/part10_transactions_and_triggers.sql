/*
Kestrel Outdoor SQL practice
Part 10 transactions, UPSERT and triggers

careful, this file changes the data
to start again run setup/kestrel_setup.sql and then part 1 and part 2 again
*/

PRAGMA foreign_keys = ON;


-- Task 10.1 saving an order with a transaction
-- part A, everything between BEGIN and COMMIT is saved together or not at all
BEGIN TRANSACTION;

INSERT INTO orders (order_id, customer_id, order_date, campaign_id, order_status, shipping_fee)
VALUES (1157, 40, '2025-12-31', NULL, 'Processing', 0.00);

-- order_item_id is left out, sqlite gives it the next number
INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount_pct) VALUES
(1157, 13, 1, 149.00, 0),
(1157, 22, 2, 39.00, 0);

UPDATE products SET stock_quantity = stock_quantity - 1 WHERE product_id = 13;
UPDATE products SET stock_quantity = stock_quantity - 2 WHERE product_id = 22;

COMMIT;

-- part B, an UPDATE without WHERE by mistake and then undo it
BEGIN TRANSACTION;
UPDATE products SET unit_price = 0;
ROLLBACK;

-- should be 0, so the rollback worked
SELECT COUNT(*) AS free_products FROM products WHERE unit_price = 0;

SELECT o.order_id, oi.product_id, oi.quantity, p.stock_quantity AS stock_now
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
WHERE o.order_id = 1157;


-- Task 10.2 UPSERT for the new delivery
-- the sandal sku already exists so it goes to DO UPDATE and adds the stock
-- excluded means the values from the row i tried to insert
-- the camera sku is new so it is just inserted
INSERT INTO products (sku, product_name, category_id, unit_cost, unit_price, weight_kg, stock_quantity, launch_date)
VALUES
('KO-FTW-004', 'Canyon Sandal', 3, 21.00, 59.00, 0.48, 40, '2025-05-05'),
('KO-NAV-005', 'Trail Camera 4K', 6, 64.00, 159.00, 0.36, 25, '2026-01-15')
ON CONFLICT(sku) DO UPDATE SET
    stock_quantity = products.stock_quantity + excluded.stock_quantity,
    is_active = 1;

SELECT product_id, sku, product_name, stock_quantity, is_active
FROM products
WHERE sku IN ('KO-FTW-004', 'KO-NAV-005');


-- Task 10.3 trigger that lowers the stock by itself
-- NEW is the row that was just inserted into order_items
CREATE TRIGGER trg_reduce_stock
AFTER INSERT ON order_items
BEGIN
    UPDATE products
    SET stock_quantity = stock_quantity - NEW.quantity
    WHERE product_id = NEW.product_id;
END;

-- stock before the test
SELECT product_id, product_name, stock_quantity AS stock_before
FROM products WHERE product_id = 6;

INSERT INTO orders (order_id, customer_id, order_date, campaign_id, order_status, shipping_fee)
VALUES (1158, 12, '2025-12-31', NULL, 'Processing', 4.95);

INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount_pct)
VALUES (1158, 6, 3, 69.00, 0);

-- should be 3 less now
SELECT product_id, product_name, stock_quantity AS stock_after
FROM products WHERE product_id = 6;


-- Task 10.4 history table for price changes
CREATE TABLE price_history (
    history_id INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id INTEGER NOT NULL REFERENCES products(product_id),
    old_price  REAL NOT NULL,
    new_price  REAL NOT NULL,
    changed_on TEXT NOT NULL DEFAULT (date('now'))
);

-- OLD is the row before the update and NEW is after
-- the WHEN part skips updates where the price did not really change
CREATE TRIGGER trg_log_price_change
AFTER UPDATE OF unit_price ON products
WHEN OLD.unit_price <> NEW.unit_price
BEGIN
    INSERT INTO price_history (product_id, old_price, new_price)
    VALUES (OLD.product_id, OLD.unit_price, NEW.unit_price);
END;

-- winter sale, 15% off all clothing
UPDATE products
SET unit_price = ROUND(unit_price * 0.85, 2)
WHERE category_id = 4;

SELECT p.product_name,
       h.old_price,
       h.new_price,
       ROUND(100.0 * (h.new_price - h.old_price) / h.old_price, 1) AS pct_change
FROM price_history h
JOIN products p ON p.product_id = h.product_id
ORDER BY p.product_name;
