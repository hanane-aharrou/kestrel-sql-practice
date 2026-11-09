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
