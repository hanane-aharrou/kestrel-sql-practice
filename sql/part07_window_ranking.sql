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
