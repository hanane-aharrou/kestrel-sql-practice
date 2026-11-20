/*
Kestrel Outdoor SQL practice
Part 8 window functions for trends (running total, LAG, LEAD, moving average)
all four tasks start with the same monthly revenue CTE except 8.3
*/


-- Task 8.1 running total of revenue
-- ORDER BY inside OVER makes SUM add up all months until the current one
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY month
)
SELECT month,
       revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2) AS running_total
FROM monthly
ORDER BY month;


-- Task 8.2 month over month growth with LAG
-- January has no month before it so those columns are NULL
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY month
)
SELECT month,
       revenue,
       LAG(revenue) OVER (ORDER BY month) AS previous_month,
       ROUND(revenue - LAG(revenue) OVER (ORDER BY month), 2) AS change,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / LAG(revenue) OVER (ORDER BY month), 1) AS growth_pct
FROM monthly
ORDER BY month;


-- Task 8.3 average days between orders for repeat customers
-- LEAD puts the next order date in the same row
-- the last order of each customer has no next order so i filter those out
WITH gaps AS (
    SELECT customer_id, order_date,
           LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS next_order_date
    FROM orders
    WHERE order_status <> 'Cancelled'
)
SELECT g.customer_id,
       c.first_name || ' ' || c.last_name AS customer_name,
       COUNT(*) + 1 AS orders,
       ROUND(AVG(julianday(g.next_order_date) - julianday(g.order_date)), 1) AS avg_days_between
FROM gaps g
JOIN customers c ON c.customer_id = g.customer_id
WHERE g.next_order_date IS NOT NULL
GROUP BY g.customer_id, customer_name
ORDER BY avg_days_between, g.customer_id;


-- Task 8.4 three month moving average and share of the year
-- ROWS BETWEEN 2 PRECEDING AND CURRENT ROW is the current month plus the two before
-- empty OVER () means the whole result so it gives the total of the year
WITH monthly AS (
    SELECT strftime('%Y-%m', o.order_date) AS month,
           ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY month
)
SELECT month,
       revenue,
       ROUND(AVG(revenue) OVER (ORDER BY month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg_3m,
       ROUND(100.0 * revenue / SUM(revenue) OVER (), 1) AS pct_of_year
FROM monthly
ORDER BY month;
