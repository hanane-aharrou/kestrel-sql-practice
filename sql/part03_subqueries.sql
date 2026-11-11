/*
Kestrel Outdoor SQL practice
Part 3 filtering with subqueries (EXISTS, NOT EXISTS, correlated, derived tables)
*/


-- Task 3.1 customers who used a campaign at least once
-- EXISTS stops looking after the first match so every customer shows only once
SELECT c.customer_id, c.first_name, c.last_name, c.country
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
      AND o.campaign_id IS NOT NULL
)
ORDER BY c.customer_id;


-- Task 3.2 products that were never returned
-- products that were never sold also show up here, they cant have returns
SELECT p.product_id, p.sku, p.product_name
FROM products p
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items oi
    JOIN returns r ON r.order_item_id = oi.order_item_id
    WHERE oi.product_id = p.product_id
)
ORDER BY p.product_id;


-- Task 3.3 more expensive than the average of their own category
-- p2 is the same products table again, the subquery runs for every product
SELECT
    c.category_name,
    p.product_name,
    p.unit_price,
    (SELECT ROUND(AVG(p2.unit_price), 2)
     FROM products p2
     WHERE p2.category_id = p.category_id) AS category_avg_price
FROM products p
JOIN categories c ON c.category_id = p.category_id
WHERE p.unit_price > (SELECT AVG(p2.unit_price)
                      FROM products p2
                      WHERE p2.category_id = p.category_id)
ORDER BY c.category_name, p.unit_price DESC;


-- Task 3.4 customers with 5 or more orders
-- the inner query can run on its own too, it is easier to check it first and then put it in brackets as t
SELECT
    c.first_name,
    c.last_name,
    t.order_count,
    t.total_spent,
    ROUND(t.total_spent / t.order_count, 2) AS avg_order_value
FROM (
    SELECT
        o.customer_id,
        COUNT(DISTINCT o.order_id) AS order_count,
        ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS total_spent
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY o.customer_id
) AS t
JOIN customers c ON c.customer_id = t.customer_id
WHERE t.order_count >= 5
ORDER BY t.total_spent DESC;
