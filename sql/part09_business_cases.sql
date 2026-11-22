/*
Kestrel Outdoor SQL practice
Part 9 business cases (pivot, funnel, cohorts, RFM)
*/


-- Task 9.1 revenue by category with one column per quarter
-- (month + 2) / 3 gives the quarter because sqlite drops the decimals
-- every CASE only lets through one quarter, the others become 0
SELECT
    c.category_name,
    ROUND(SUM(CASE WHEN (CAST(strftime('%m', o.order_date) AS INTEGER) + 2) / 3 = 1
                   THEN oi.quantity * oi.unit_price * (1 - oi.discount_pct) ELSE 0 END), 2) AS q1,
    ROUND(SUM(CASE WHEN (CAST(strftime('%m', o.order_date) AS INTEGER) + 2) / 3 = 2
                   THEN oi.quantity * oi.unit_price * (1 - oi.discount_pct) ELSE 0 END), 2) AS q2,
    ROUND(SUM(CASE WHEN (CAST(strftime('%m', o.order_date) AS INTEGER) + 2) / 3 = 3
                   THEN oi.quantity * oi.unit_price * (1 - oi.discount_pct) ELSE 0 END), 2) AS q3,
    ROUND(SUM(CASE WHEN (CAST(strftime('%m', o.order_date) AS INTEGER) + 2) / 3 = 4
                   THEN oi.quantity * oi.unit_price * (1 - oi.discount_pct) ELSE 0 END), 2) AS q4,
    ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS total
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
JOIN categories c ON c.category_id = p.category_id
WHERE o.order_status <> 'Cancelled'
GROUP BY c.category_name
ORDER BY total DESC;


-- Task 9.2 website funnel by traffic source
-- revenue per order goes in a CTE first, one row per order
-- if i join sessions straight to order_items the revenue gets counted too many times
WITH order_revenue AS (
    SELECT o.order_id,
           SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY o.order_id
)
SELECT
    s.traffic_source,
    COUNT(*) AS sessions,
    COUNT(s.converted_order_id) AS conversions,
    ROUND(100.0 * COUNT(s.converted_order_id) / COUNT(*), 1) AS conversion_rate_pct,
    ROUND(COALESCE(SUM(r.revenue), 0), 2) AS revenue,
    ROUND(COALESCE(SUM(r.revenue), 0) / COUNT(*), 2) AS revenue_per_session
FROM web_sessions s
LEFT JOIN order_revenue r ON r.order_id = s.converted_order_id
GROUP BY s.traffic_source
ORDER BY revenue_per_session DESC;


-- Task 9.3 cohort retention
-- cohort = month of the first order, came back = ordered again in a later month
-- comparing months as text works because the year comes first and then the month
WITH first_orders AS (
    SELECT customer_id,
           MIN(strftime('%Y-%m', order_date)) AS cohort_month
    FROM orders
    WHERE order_status <> 'Cancelled'
    GROUP BY customer_id
),
came_back AS (
    SELECT DISTINCT f.customer_id
    FROM first_orders f
    JOIN orders o ON o.customer_id = f.customer_id
    WHERE o.order_status <> 'Cancelled'
      AND strftime('%Y-%m', o.order_date) > f.cohort_month
)
SELECT f.cohort_month,
       COUNT(*) AS cohort_size,
       COUNT(r.customer_id) AS returned_customers,
       ROUND(100.0 * COUNT(r.customer_id) / COUNT(*), 1) AS retention_pct
FROM first_orders f
LEFT JOIN came_back r ON r.customer_id = f.customer_id
GROUP BY f.cohort_month
ORDER BY f.cohort_month;


-- Task 9.4 RFM segmentation
-- recency, frequency and money per customer, then a score from 1 to 3 for each
-- 3 is always the best score, customer_id in the ORDER BY makes ties always land the same way
-- the order of the WHEN lines matters because the first true one wins
WITH rfm AS (
    SELECT o.customer_id,
           CAST(julianday('2025-12-31') - julianday(MAX(o.order_date)) AS INTEGER) AS recency_days,
           COUNT(DISTINCT o.order_id) AS frequency,
           ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2) AS monetary
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY o.customer_id
),
scored AS (
    SELECT customer_id, recency_days, frequency, monetary,
           NTILE(3) OVER (ORDER BY recency_days DESC, customer_id) AS r_score,
           NTILE(3) OVER (ORDER BY frequency, customer_id) AS f_score,
           NTILE(3) OVER (ORDER BY monetary, customer_id) AS m_score
    FROM rfm
)
SELECT customer_id, recency_days, frequency, monetary,
       r_score, f_score, m_score,
       CASE
           WHEN r_score = 3 AND f_score = 3 THEN 'Champions'
           WHEN r_score >= 2 AND f_score >= 2 THEN 'Loyal'
           WHEN r_score = 3 AND f_score = 1 THEN 'New'
           WHEN r_score = 1 AND f_score >= 2 THEN 'At risk'
           WHEN r_score = 1 THEN 'Lost'
           ELSE 'Needs attention'
       END AS segment
FROM scored
ORDER BY r_score + f_score + m_score DESC, monetary DESC;
