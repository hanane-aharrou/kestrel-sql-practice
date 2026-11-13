/*
Kestrel Outdoor SQL practice
Part 4 more joins (self join, filter in ON, CROSS JOIN, range join)
*/


-- Task 4.1 employees and their managers
-- same table two times, e is the employee and m is the manager
-- LEFT JOIN or the CEO is gone because she has no manager
SELECT
    e.employee_id,
    e.first_name || ' ' || e.last_name AS employee_name,
    e.job_title,
    COALESCE(m.first_name || ' ' || m.last_name, 'No manager') AS manager_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id
ORDER BY e.employee_id;


-- Task 4.2 revenue for every campaign, also the ones with no orders
-- the cancelled filter has to be in the ON part
-- with the filter in WHERE the Podcast Sponsorship row disappears
SELECT
    c.campaign_name,
    c.channel,
    c.spend,
    COUNT(DISTINCT o.order_id) AS orders,
    COALESCE(ROUND(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 2), 0) AS revenue,
    ROUND(COALESCE(SUM(oi.quantity * oi.unit_price * (1 - oi.discount_pct)), 0) / c.spend, 2) AS revenue_per_euro
FROM marketing_campaigns c
LEFT JOIN orders o
       ON o.campaign_id = c.campaign_id
      AND o.order_status <> 'Cancelled'
LEFT JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY c.campaign_id, c.campaign_name, c.channel, c.spend
ORDER BY revenue_per_euro DESC;


-- Task 4.3 grid of every category and month in Q1
-- the CROSS JOIN makes all 18 combinations first
-- then the LEFT JOIN adds the units, COALESCE puts 0 where nothing was sold
SELECT
    c.category_name,
    m.month,
    COALESCE(s.units_sold, 0) AS units_sold
FROM categories c
CROSS JOIN (
    SELECT '2025-01' AS month
    UNION ALL SELECT '2025-02'
    UNION ALL SELECT '2025-03'
) AS m
LEFT JOIN (
    SELECT p.category_id,
           strftime('%Y-%m', o.order_date) AS month,
           SUM(oi.quantity) AS units_sold
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p ON p.product_id = oi.product_id
    WHERE o.order_status <> 'Cancelled'
    GROUP BY p.category_id, month
) AS s ON s.category_id = c.category_id AND s.month = m.month
ORDER BY c.category_name, m.month;


-- Task 4.4 all orders during each campaign compared to the ones that used it
-- the join is on a date range instead of an equals sign
SELECT
    c.campaign_name,
    c.start_date,
    c.end_date,
    COUNT(o.order_id) AS orders_in_window,
    SUM(CASE WHEN o.campaign_id = c.campaign_id THEN 1 ELSE 0 END) AS orders_using_campaign,
    COUNT(o.order_id) - SUM(CASE WHEN o.campaign_id = c.campaign_id THEN 1 ELSE 0 END) AS other_orders
FROM marketing_campaigns c
LEFT JOIN orders o ON o.order_date BETWEEN c.start_date AND c.end_date
GROUP BY c.campaign_id, c.campaign_name, c.start_date, c.end_date
ORDER BY c.start_date;
