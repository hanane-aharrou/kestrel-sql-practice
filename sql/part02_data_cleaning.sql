/*
Kestrel Outdoor SQL practice
Part 2 cleaning the messy newsletter signups
*/


-- Task 2.1 names and emails
-- TRIM first so the spaces at the start dont break INSTR
-- INSTR finds the first space and SUBSTR cuts the name there
-- capital first letter with UPPER on letter 1 and LOWER on the rest
SELECT
    signup_id,
    full_name,
    UPPER(SUBSTR(SUBSTR(TRIM(full_name), 1, INSTR(TRIM(full_name), ' ') - 1), 1, 1))
        || LOWER(SUBSTR(SUBSTR(TRIM(full_name), 1, INSTR(TRIM(full_name), ' ') - 1), 2)) AS first_name,
    UPPER(SUBSTR(SUBSTR(TRIM(full_name), INSTR(TRIM(full_name), ' ') + 1), 1, 1))
        || LOWER(SUBSTR(SUBSTR(TRIM(full_name), INSTR(TRIM(full_name), ' ') + 1), 2)) AS last_name,
    LOWER(TRIM(email)) AS email_clean
FROM newsletter_signups
ORDER BY signup_id;
-- note to self, 'de Vries' turns into 'De vries', so this is not perfect for every name


-- Task 2.2 countries and phone numbers
-- UPPER and TRIM make germany, Germany and GERMANY all the same before the CASE
-- for phones NULLIF turns '' into NULL, then REPLACE takes out spaces, dashes and dots
-- and a number starting with 00 gets a + instead
SELECT
    signup_id,
    country,
    CASE
        WHEN UPPER(TRIM(country)) IN ('GERMANY', 'DE', 'DEUTSCHLAND') THEN 'Germany'
        WHEN UPPER(TRIM(country)) IN ('UK', 'U.K.', 'UNITED KINGDOM') THEN 'UK'
        WHEN UPPER(TRIM(country)) IN ('NETHERLANDS', 'NL', 'THE NETHERLANDS') THEN 'Netherlands'
        WHEN UPPER(TRIM(country)) IN ('FRANCE', 'FR') THEN 'France'
        WHEN UPPER(TRIM(country)) IN ('SPAIN', 'ES') THEN 'Spain'
        WHEN UPPER(TRIM(country)) IN ('ITALY', 'IT') THEN 'Italy'
        WHEN UPPER(TRIM(country)) IN ('IRELAND', 'IE') THEN 'Ireland'
        WHEN UPPER(TRIM(country)) IN ('AUSTRIA', 'AT') THEN 'Austria'
        WHEN UPPER(TRIM(country)) IN ('SWEDEN', 'SE') THEN 'Sweden'
        WHEN UPPER(TRIM(country)) IN ('DENMARK', 'DK') THEN 'Denmark'
        WHEN UPPER(TRIM(country)) IN ('SWITZERLAND', 'CH') THEN 'Switzerland'
        WHEN UPPER(TRIM(country)) IN ('PORTUGAL', 'PT') THEN 'Portugal'
        ELSE TRIM(country)
    END AS country_clean,
    phone,
    CASE
        WHEN REPLACE(REPLACE(REPLACE(NULLIF(TRIM(phone), ''), ' ', ''), '-', ''), '.', '') LIKE '00%'
            THEN '+' || SUBSTR(REPLACE(REPLACE(REPLACE(NULLIF(TRIM(phone), ''), ' ', ''), '-', ''), '.', ''), 3)
        ELSE REPLACE(REPLACE(REPLACE(NULLIF(TRIM(phone), ''), ' ', ''), '-', ''), '.', '')
    END AS phone_clean
FROM newsletter_signups
ORDER BY signup_id;


-- Task 2.3 dates in two formats
-- the DD/MM/YYYY ones get rebuilt as year month day with SUBSTR
-- each _ in LIKE is exactly one character
SELECT
    signup_id,
    signup_date,
    CASE
        WHEN signup_date LIKE '__/__/____'
            THEN SUBSTR(signup_date, 7, 4) || '-' || SUBSTR(signup_date, 4, 2) || '-' || SUBSTR(signup_date, 1, 2)
        ELSE signup_date
    END AS signup_date_clean,
    strftime('%Y-%m',
        CASE
            WHEN signup_date LIKE '__/__/____'
                THEN SUBSTR(signup_date, 7, 4) || '-' || SUBSTR(signup_date, 4, 2) || '-' || SUBSTR(signup_date, 1, 2)
            ELSE signup_date
        END) AS signup_month
FROM newsletter_signups
ORDER BY signup_date_clean, signup_id;


-- Task 2.4 duplicates and the clean table
-- step 1 which emails are there more than once
SELECT LOWER(TRIM(email)) AS email_clean, COUNT(*) AS times_signed_up
FROM newsletter_signups
GROUP BY LOWER(TRIM(email))
HAVING COUNT(*) > 1;

-- step 2 save the clean version, only the first signup_id of every email
-- this is everything from 2.1 to 2.3 together, part 5 uses this table
DROP TABLE IF EXISTS newsletter_clean;

CREATE TABLE newsletter_clean AS
SELECT
    signup_id,
    UPPER(SUBSTR(SUBSTR(TRIM(full_name), 1, INSTR(TRIM(full_name), ' ') - 1), 1, 1))
        || LOWER(SUBSTR(SUBSTR(TRIM(full_name), 1, INSTR(TRIM(full_name), ' ') - 1), 2)) AS first_name,
    UPPER(SUBSTR(SUBSTR(TRIM(full_name), INSTR(TRIM(full_name), ' ') + 1), 1, 1))
        || LOWER(SUBSTR(SUBSTR(TRIM(full_name), INSTR(TRIM(full_name), ' ') + 1), 2)) AS last_name,
    LOWER(TRIM(email)) AS email,
    CASE
        WHEN UPPER(TRIM(country)) IN ('GERMANY', 'DE', 'DEUTSCHLAND') THEN 'Germany'
        WHEN UPPER(TRIM(country)) IN ('UK', 'U.K.', 'UNITED KINGDOM') THEN 'UK'
        WHEN UPPER(TRIM(country)) IN ('NETHERLANDS', 'NL', 'THE NETHERLANDS') THEN 'Netherlands'
        WHEN UPPER(TRIM(country)) IN ('FRANCE', 'FR') THEN 'France'
        WHEN UPPER(TRIM(country)) IN ('SPAIN', 'ES') THEN 'Spain'
        WHEN UPPER(TRIM(country)) IN ('ITALY', 'IT') THEN 'Italy'
        WHEN UPPER(TRIM(country)) IN ('IRELAND', 'IE') THEN 'Ireland'
        WHEN UPPER(TRIM(country)) IN ('AUSTRIA', 'AT') THEN 'Austria'
        WHEN UPPER(TRIM(country)) IN ('SWEDEN', 'SE') THEN 'Sweden'
        WHEN UPPER(TRIM(country)) IN ('DENMARK', 'DK') THEN 'Denmark'
        WHEN UPPER(TRIM(country)) IN ('SWITZERLAND', 'CH') THEN 'Switzerland'
        WHEN UPPER(TRIM(country)) IN ('PORTUGAL', 'PT') THEN 'Portugal'
        ELSE TRIM(country)
    END AS country,
    CASE
        WHEN REPLACE(REPLACE(REPLACE(NULLIF(TRIM(phone), ''), ' ', ''), '-', ''), '.', '') LIKE '00%'
            THEN '+' || SUBSTR(REPLACE(REPLACE(REPLACE(NULLIF(TRIM(phone), ''), ' ', ''), '-', ''), '.', ''), 3)
        ELSE REPLACE(REPLACE(REPLACE(NULLIF(TRIM(phone), ''), ' ', ''), '-', ''), '.', '')
    END AS phone,
    CASE
        WHEN signup_date LIKE '__/__/____'
            THEN SUBSTR(signup_date, 7, 4) || '-' || SUBSTR(signup_date, 4, 2) || '-' || SUBSTR(signup_date, 1, 2)
        ELSE signup_date
    END AS signup_date,
    signup_source
FROM newsletter_signups
WHERE signup_id IN (
    SELECT MIN(signup_id)
    FROM newsletter_signups
    GROUP BY LOWER(TRIM(email))
);

-- step 3 should be 26 rows
SELECT COUNT(*) AS clean_rows FROM newsletter_clean;
