# Kestrel Outdoor SQL Practice

This is my second SQL practice project. After the basics in my first project I wanted to learn the things that come up in real analyst work, so this one goes further with data cleaning, CTEs, window functions and some typical business questions like cohorts and RFM.

Kestrel Outdoor is a made up online shop for hiking and camping gear. The tasks and the dataset come from a practice workbook, the queries are my own answers. Everything runs in SQLite (I used DB Browser for SQLite).

## The data

The setup script creates 10 tables with data for the year 2025

* categories and products (24 products in 6 categories)
* customers (40 customers in different European countries)
* orders and order_items (156 orders, 275 order lines)
* returns
* marketing_campaigns (8 campaigns with their spend)
* web_sessions (486 website visits with the traffic source)
* employees (with a manager_id so it can be used for an org chart)
* newsletter_signups (raw export with messy names, emails, countries, phones and dates)

Revenue is always calculated as `quantity * unit_price * (1 - discount_pct)` and cancelled orders are not counted.

## Files

* setup/kestrel_setup.sql creates and fills all the tables
* sql/part01_design_and_constraints.sql has CHECK, DEFAULT and UNIQUE constraints, ALTER TABLE and indexes
* sql/part02_data_cleaning.sql cleans the newsletter data with TRIM, SUBSTR, INSTR, REPLACE, NULLIF and CASE and removes duplicates
* sql/part03_subqueries.sql uses EXISTS, NOT EXISTS, correlated subqueries and a subquery in FROM
* sql/part04_joins.sql has a self join, a LEFT JOIN with the filter in ON, a CROSS JOIN and a join on a date range
* sql/part05_set_operations.sql uses UNION, UNION ALL, INTERSECT and EXCEPT
* sql/part06_ctes.sql has normal CTEs and two recursive CTEs (org chart and a calendar of days)
* sql/part07_window_ranking.sql uses ROW_NUMBER, RANK, DENSE_RANK and NTILE
* sql/part08_window_trends.sql has a running total, LAG, LEAD and a moving average
* sql/part09_business_cases.sql has a pivot, a website funnel, cohort retention and RFM segmentation
* sql/part10_transactions_and_triggers.sql uses BEGIN, COMMIT, ROLLBACK, UPSERT and two triggers

## How to run it

1. Make a new empty database in DB Browser for SQLite, for example kestrel.db
2. Run setup/kestrel_setup.sql in the Execute SQL tab
3. Run the part files in order. Part 5 needs the newsletter_clean table from part 2

Part 10 changes the data on purpose (new orders, new prices). If you want to start over just run the setup script again and then part 1 and part 2.

Window functions need SQLite 3.25 or newer, every recent DB Browser version is fine.

## Some things I found in the data

* Loyal customers with 5 or more orders are only 10 people but they bring about 61 percent of the revenue
* November was the best month (Black Friday) and February the weakest
* Social Media brings the most revenue per website visit, Organic Search has a lot of visits but converts the worst
* The Podcast Sponsorship campaign cost 3000 EUR and did not bring one order with its code, although there were 10 orders in that month anyway
* Tents and Shelters is the biggest category, Clothing sells mostly in Q4

## What I learned

* A filter on the right table of a LEFT JOIN belongs in the ON part, in WHERE it removes the rows without a match
* Window functions cannot go in WHERE, so I calculate them in a CTE first and filter after that
* RANK skips numbers after a tie and DENSE_RANK does not
* When one table has many rows per key it is better to aggregate first and join after, otherwise the numbers get counted twice
* A recursive CTE needs a stop condition or it never ends
* ROLLBACK really saved me in the test where I updated all prices without a WHERE
* Cleaning data takes a lot of small steps and automatic rules are never perfect, for example 'de Vries' becomes 'De vries'
