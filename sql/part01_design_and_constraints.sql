/*
Kestrel Outdoor SQL practice
Part 1 database design, constraints and indexes

run setup/kestrel_setup.sql first, it creates the 10 tables with the data
*/

PRAGMA foreign_keys = ON;


-- Task 1.1 row count for every table
-- one SELECT per table and UNION ALL puts them under each other
SELECT 'categories' AS table_name, COUNT(*) AS row_count FROM categories
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'customers', COUNT(*) FROM customers
UNION ALL
SELECT 'employees', COUNT(*) FROM employees
UNION ALL
SELECT 'marketing_campaigns', COUNT(*) FROM marketing_campaigns
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'returns', COUNT(*) FROM returns
UNION ALL
SELECT 'web_sessions', COUNT(*) FROM web_sessions
UNION ALL
SELECT 'newsletter_signups', COUNT(*) FROM newsletter_signups;


-- Task 1.2 reviews table that checks the data by itself
-- rating has to be 1 to 5 and one customer can review a product only once
-- the default for review_date needs brackets because date('now') is an expression
CREATE TABLE product_reviews (
    review_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id  INTEGER NOT NULL REFERENCES products(product_id),
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    rating      INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
    review_text TEXT,
    is_verified INTEGER NOT NULL DEFAULT 0 CHECK (is_verified IN (0, 1)),
    review_date TEXT NOT NULL DEFAULT (date('now')),
    UNIQUE (product_id, customer_id)
);

INSERT INTO product_reviews (product_id, customer_id, rating, review_text, is_verified, review_date) VALUES
(1, 2, 5, 'Survived a storm in the Alps', 1, '2025-07-02'),
(1, 13, 4, 'Light and quick to pitch', 1, '2025-08-11'),
(5, 21, 5, 'Best pack I have owned', 1, '2025-06-20'),
(9, 7, 3, 'Great grip but runs small', 1, '2025-05-14'),
(13, 18, 4, 'Kept me dry all day', 0, '2025-10-03'),
(18, 5, 5, 'Coffee still hot after 8 hours', 1, '2025-09-09'),
(21, 9, 2, 'Battery life is too short', 1, '2025-11-21'),
(22, 14, 4, 'Very bright for the price', 0, '2025-12-01');

-- quick check, should be 8 reviews
SELECT COUNT(*) AS reviews,
       ROUND(AVG(rating), 2) AS avg_rating,
       SUM(is_verified) AS verified_reviews
FROM product_reviews;


-- Task 1.3 testing the constraints
-- these three inserts fail on purpose so i left them commented out
-- remove the comment marks from one of them at a time to see the error

-- fails the CHECK because rating is 6
-- INSERT INTO product_reviews (product_id, customer_id, rating, review_text)
-- VALUES (2, 3, 6, 'Amazing');

-- fails UNIQUE because customer 2 already reviewed product 1
-- INSERT INTO product_reviews (product_id, customer_id, rating, review_text)
-- VALUES (1, 2, 1, 'Changed my mind');

-- fails the FOREIGN KEY because product 99 does not exist
-- INSERT INTO product_reviews (product_id, customer_id, rating, review_text)
-- VALUES (99, 3, 4, 'Ghost product');

-- this one works and uses the default values for is_verified and review_date
INSERT INTO product_reviews (product_id, customer_id, rating, review_text)
VALUES (6, 21, 4, 'Perfect day pack');

SELECT review_id, product_id, customer_id, rating, is_verified, review_date
FROM product_reviews
WHERE product_id = 6 AND customer_id = 21;


-- Task 1.4 new column and two indexes
ALTER TABLE products ADD COLUMN is_active INTEGER NOT NULL DEFAULT 1;

-- out of stock products are not active
UPDATE products
SET is_active = 0
WHERE stock_quantity = 0;

CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_date ON orders(order_date);

-- the plan should say it uses idx_orders_customer
EXPLAIN QUERY PLAN
SELECT * FROM orders WHERE customer_id = 5;

SELECT product_id, sku, product_name, stock_quantity, is_active
FROM products
WHERE is_active = 0;
