-- Credit Card Fraud Analysis
-- Vishal Singh

CREATE DATABASE FraudDB;
GO

USE FraudDB;
GO

CREATE TABLE transactions (
    id INT,
    trans_date_trans_time DATETIME,
    cc_num BIGINT,
    merchant VARCHAR(100),
    category VARCHAR(50),
    amt DECIMAL(10, 2),
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender VARCHAR(1),
    street VARCHAR(100),
    city VARCHAR(50),
    state VARCHAR(2),
    zip INT,
    lat FLOAT,
    long FLOAT,
    city_pop INT,
    job VARCHAR(100),
    dob DATE,
    trans_num VARCHAR(50),
    unix_time BIGINT,
    merch_lat FLOAT,
    merch_long FLOAT,
    is_fraud INT
);
GO

BULK INSERT transactions
FROM 'C:\Data\fraudTrain.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0d0a');

BULK INSERT transactions
FROM 'C:\Data\fraudTest.csv'
WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0d0a');
GO

-- Check the data
SELECT TOP 10 * FROM transactions;

SELECT COUNT(*) AS total_rows FROM transactions;


-- 1. Total transactions and fraud transactions
SELECT
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_transactions,
    SUM(is_fraud) * 100.0 / COUNT(*) AS fraud_percentage
FROM transactions;


-- 2. Total amount and fraud amount
SELECT
    SUM(amt) AS total_amount,
    SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END) AS fraud_amount,
    SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END) * 100.0 / SUM(amt) AS fraud_amount_percentage
FROM transactions;


-- 3. Average amount of fraud and genuine transactions
SELECT
    is_fraud,
    COUNT(*) AS transactions,
    AVG(amt) AS average_amount
FROM transactions
GROUP BY is_fraud;


-- 4. Fraud by category
SELECT
    category,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_transactions,
    SUM(is_fraud) * 100.0 / COUNT(*) AS fraud_percentage,
    SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END) AS fraud_amount
FROM transactions
GROUP BY category
ORDER BY fraud_amount DESC;


-- 5. Fraud by hour of the day
SELECT
    DATEPART(HOUR, trans_date_trans_time) AS transaction_hour,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_transactions,
    SUM(is_fraud) * 100.0 / COUNT(*) AS fraud_percentage
FROM transactions
GROUP BY DATEPART(HOUR, trans_date_trans_time)
ORDER BY transaction_hour;


-- 6. Night (10 PM to 3 AM) vs day transactions
SELECT
    CASE
        WHEN DATEPART(HOUR, trans_date_trans_time) >= 22
          OR DATEPART(HOUR, trans_date_trans_time) <= 3 THEN 'Night'
        ELSE 'Day'
    END AS time_of_day,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_transactions,
    SUM(is_fraud) * 100.0 / COUNT(*) AS fraud_percentage
FROM transactions
GROUP BY
    CASE
        WHEN DATEPART(HOUR, trans_date_trans_time) >= 22
          OR DATEPART(HOUR, trans_date_trans_time) <= 3 THEN 'Night'
        ELSE 'Day'
    END;


-- 7. Fraud by amount range
SELECT
    amount_range,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_transactions,
    SUM(is_fraud) * 100.0 / COUNT(*) AS fraud_percentage
FROM (
    SELECT
        is_fraud,
        CASE
            WHEN amt < 50 THEN '1. Below 50'
            WHEN amt < 100 THEN '2. 50 - 99'
            WHEN amt < 200 THEN '3. 100 - 199'
            WHEN amt < 500 THEN '4. 200 - 499'
            WHEN amt < 1000 THEN '5. 500 - 999'
            ELSE '6. 1000 and above'
        END AS amount_range
    FROM transactions
) AS t
GROUP BY amount_range
ORDER BY amount_range;


-- 8. Fraud by age group
SELECT
    age_group,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_transactions,
    SUM(is_fraud) * 100.0 / COUNT(*) AS fraud_percentage
FROM (
    SELECT
        is_fraud,
        CASE
            WHEN DATEDIFF(YEAR, dob, trans_date_trans_time) < 25 THEN '1. Below 25'
            WHEN DATEDIFF(YEAR, dob, trans_date_trans_time) < 35 THEN '2. 25 - 34'
            WHEN DATEDIFF(YEAR, dob, trans_date_trans_time) < 45 THEN '3. 35 - 44'
            WHEN DATEDIFF(YEAR, dob, trans_date_trans_time) < 55 THEN '4. 45 - 54'
            WHEN DATEDIFF(YEAR, dob, trans_date_trans_time) < 65 THEN '5. 55 - 64'
            ELSE '6. 65 and above'
        END AS age_group
    FROM transactions
) AS t
GROUP BY age_group
ORDER BY age_group;


-- 9. Fraud by gender
SELECT
    gender,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_transactions,
    SUM(is_fraud) * 100.0 / COUNT(*) AS fraud_percentage
FROM transactions
GROUP BY gender;


-- 10. Fraud by month
SELECT
    YEAR(trans_date_trans_time) AS transaction_year,
    MONTH(trans_date_trans_time) AS transaction_month,
    SUM(is_fraud) AS fraud_transactions,
    SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END) AS fraud_amount
FROM transactions
GROUP BY YEAR(trans_date_trans_time), MONTH(trans_date_trans_time)
ORDER BY transaction_year, transaction_month;


-- 11. Top 10 states by fraud amount
SELECT TOP 10
    state,
    SUM(is_fraud) AS fraud_transactions,
    SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END) AS fraud_amount
FROM transactions
GROUP BY state
ORDER BY fraud_amount DESC;


-- 12. Top 10 merchants by fraud amount
SELECT TOP 10
    merchant,
    category,
    SUM(is_fraud) AS fraud_transactions,
    SUM(CASE WHEN is_fraud = 1 THEN amt ELSE 0 END) AS fraud_amount
FROM transactions
GROUP BY merchant, category
ORDER BY fraud_amount DESC;


-- 13. Fraud by day of the week
SELECT
    DATENAME(WEEKDAY, trans_date_trans_time) AS day_name,
    COUNT(*) AS total_transactions,
    SUM(is_fraud) AS fraud_transactions,
    SUM(is_fraud) * 100.0 / COUNT(*) AS fraud_percentage
FROM transactions
GROUP BY DATENAME(WEEKDAY, trans_date_trans_time)
ORDER BY fraud_percentage DESC;


-- 14. Number of cards that had at least one fraud
SELECT
    COUNT(DISTINCT cc_num) AS cards_with_fraud
FROM transactions
WHERE is_fraud = 1;
