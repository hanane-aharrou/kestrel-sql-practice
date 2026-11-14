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

Revenue is always calculated as quantity * unit_price * (1 - discount_pct) and cancelled orders are not counted.

## Files

* setup/kestrel_setup.sql creates and fills all the tables
* sql/part01_design_and_constraints.sql has CHECK, DEFAULT and UNIQUE constraints, ALTER TABLE and indexes
* sql/part02_data_cleaning.sql cleans the newsletter data with TRIM, SUBSTR, INSTR, REPLACE, NULLIF and CASE and removes duplicates
* sql/part03_subqueries.sql uses EXISTS, NOT EXISTS, correlated subqueries and a subquery in FROM
* sql/part04_joins.sql has a self join, a LEFT JOIN with the filter in ON, a CROSS JOIN and a join on a date range
* sql/part05_set_operations.sql uses UNION, UNION ALL, INTERSECT and EXCEPT

## How to run it

1. Make a new empty database in DB Browser for SQLite, for example kestrel.db
2. Run setup/kestrel_setup.sql in the Execute SQL tab
3. Run the part files in order. Part 5 needs the newsletter_clean table from part 2