/*
Kestrel Outdoor SQL practice
Part 7 window functions for ranking (ROW_NUMBER, RANK, DENSE_RANK, NTILE)
*/


-- Task 7.1 first order of every customer
-- ROW_NUMBER starts again at 1 for each customer because of PARTITION BY
-- i cant use order_number in WHERE in the same query, so it goes in a CTE first
WITH numbered AS (
    SELECT order_id, customer_id, order_date, campaign_id,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS order_number
    FROM orders
)
SELECT n.customer_id,
       n.order_id,
       n.order_date,
       COALESCE(mc.campaign_name, 'No campaign') AS first_campaign
FROM numbered n
LEFT JOIN marketing_campaigns mc ON mc.campaign_id = n.campaign_id
WHERE n.order_number = 1
ORDER BY n.order_date, n.customer_id;


-- Task 7.2 best sellers, RANK compared with DENSE_RANK
-- with ties RANK skips numbers and DENSE_RANK does not
WITH units AS (
    SELECT p.product_name, SUM(oi.quantity) AS units_sold
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY p.product_id, p.product_name
)
SELECT product_name,
       units_sold,
       RANK() OVER (ORDER BY units_sold DESC) AS rank_with_gaps,
       DENSE_RANK() OVER (ORDER BY units_sold DESC) AS dense_rank
FROM units
ORDER BY units_sold DESC, product_name;


-- Task 7.3 top 2 products by revenue in each category
-- this is the top N per group pattern, CTE plus ROW_NUMBER plus a filter
WITH product_revenue AS (
    SELECT c.category_name, p.product_name,
           ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p ON p.product_id = oi.product_id
    JOIN categories c ON c.category_id = p.category_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY c.category_name, p.product_name
),
ranked AS (
    SELECT category_name, product_name, revenue,
           ROW_NUMBER() OVER (PARTITION BY category_name ORDER BY revenue DESC) AS rn
    FROM product_revenue
)
SELECT category_name, rn, product_name, revenue
FROM ranked
WHERE rn <= 2
ORDER BY category_name, rn;


-- Task 7.4 customers in 4 groups by spend
-- NTILE(4) splits them into 4 groups that are almost the same size
WITH spend AS (
    SELECT c.customer_id,
           c.first_name || ' ' || c.last_name AS customer_name,
           ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS total_spent
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY c.customer_id, customer_name
),
bucketed AS (
    SELECT customer_name, total_spent,
           NTILE(4) OVER (ORDER BY total_spent DESC) AS spend_quartile
    FROM spend
)
SELECT customer_name, total_spent, spend_quartile,
       CASE spend_quartile
           WHEN 1 THEN 'Top 25%'
           WHEN 2 THEN 'Upper middle'
           WHEN 3 THEN 'Lower middle'
           ELSE 'Bottom 25%'
       END AS quartile_label
FROM bucketed
ORDER BY total_spent DESC;
