/*
Kestrel Outdoor SQL practice
Part 5 set operations (UNION, UNION ALL, INTERSECT, EXCEPT)
needs the newsletter_clean table from part 2
*/


-- Task 5.1 one list with every email only once
-- UNION removes the duplicates by itself
SELECT LOWER(email) AS email FROM customers
UNION
SELECT email FROM newsletter_clean
ORDER BY email;


-- Task 5.2 timeline for customer 38
-- all three parts need the same 4 columns in the same order
-- the text in the second column tells me where the row came from
SELECT signup_date AS activity_date,
       'Signed up' AS activity,
       customer_id AS reference_id,
       acquisition_channel AS detail
FROM customers
WHERE customer_id = 38

UNION ALL

SELECT order_date, 'Order placed', order_id, order_status
FROM orders
WHERE customer_id = 38

UNION ALL

SELECT r.return_date, 'Item returned', r.return_id, r.reason
FROM returns r
JOIN order_items oi ON oi.order_item_id = r.order_item_id
JOIN orders o ON o.order_id = oi.order_id
WHERE o.customer_id = 38

ORDER BY activity_date, activity;


-- Task 5.3 subscribers that are already customers
SELECT LOWER(email) AS email FROM customers
INTERSECT
SELECT email FROM newsletter_clean
ORDER BY email;


-- Task 5.4 subscribers that never ordered
-- EXCEPT gives the emails, the outer query gets the rest of the details
SELECT first_name, last_name, email, country, signup_date
FROM newsletter_clean
WHERE email IN (
    SELECT email FROM newsletter_clean
    EXCEPT
    SELECT LOWER(email) FROM customers
)
ORDER BY signup_date;
