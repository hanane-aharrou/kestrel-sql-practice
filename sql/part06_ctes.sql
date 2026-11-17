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


-- Task 6.3 org chart with a recursive CTE
-- the first part finds the CEO, the second part keeps adding the people below
-- it stops by itself when nobody new is found
WITH RECURSIVE org AS (
    SELECT employee_id, first_name, last_name, job_title,
           1 AS level,
           first_name AS path
    FROM employees
    WHERE manager_id IS NULL

    UNION ALL

    SELECT e.employee_id, e.first_name, e.last_name, e.job_title,
           org.level + 1,
           org.path || ' > ' || e.first_name
    FROM employees e
    JOIN org ON e.manager_id = org.employee_id
)
SELECT level,
       first_name || ' ' || last_name AS employee_name,
       job_title,
       path
FROM org
ORDER BY path;


-- Task 6.4 every day in December with the number of orders
-- recursive CTE that adds one day each time until the 31st
-- COUNT(o.order_id) gives 0 for empty days, COUNT(*) would give 1
WITH RECURSIVE days(day) AS (
    SELECT '2025-12-01'
    UNION ALL
    SELECT date(day, '+1 day') FROM days WHERE day < '2025-12-31'
)
SELECT d.day,
       strftime('%w', d.day) AS weekday,
       COUNT(o.order_id) AS orders
FROM days d
LEFT JOIN orders o ON o.order_date = d.day
GROUP BY d.day
ORDER BY d.day;
