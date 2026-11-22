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
