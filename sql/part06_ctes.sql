/*
Kestrel Outdoor SQL practice
Part 6 common table expressions (WITH and WITH RECURSIVE)
*/


-- Task 6.1 months that beat the average month
-- the CTE is used two times, once in FROM and once inside the subquery
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY month
)
SELECT month, revenue
FROM monthly
WHERE revenue > (SELECT AVG(revenue) FROM monthly)
ORDER BY revenue DESC;


-- Task 6.2 loyal, repeat and one time customers
-- first CTE per customer, second CTE adds the label, then group by the label
-- 100.0 instead of 100 so the division keeps the decimals
WITH customer_orders AS (
    SELECT o.customer_id,
           COUNT(DISTINCT o.order_id) AS order_count,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)) AS total_spent
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY o.customer_id
),
segmented AS (
    SELECT customer_id, order_count, total_spent,
           CASE
               WHEN order_count >= 5 THEN 'Loyal'
               WHEN order_count >= 2 THEN 'Repeat'
               ELSE 'One time'
           END AS segment
    FROM customer_orders
)
SELECT
    segment,
    COUNT(*) AS customers,
    ROUND(SUM(total_spent), 2) AS revenue,
    ROUND(AVG(total_spent), 2) AS avg_spent_per_customer,
    ROUND(100.0 * SUM(total_spent) / (SELECT SUM(total_spent) FROM segmented), 1) AS revenue_share_pct
FROM segmented
GROUP BY segment
ORDER BY revenue DESC;
