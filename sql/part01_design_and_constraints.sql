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
