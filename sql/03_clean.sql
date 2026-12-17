/* STEP 3: CLEAN. Raw tables stay untouched. Results go into clean tables. */
USE FreshBoxDB;
GO
DROP TABLE IF EXISTS clean.customers, clean.products, clean.orders, clean.order_items;
GO

-- Customers: keep one row per ID, and write every district the same way
WITH numbered AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY signup_date) AS rn
    FROM raw.customers
)
SELECT customer_id,
       COALESCE('Praha ' + NULLIF(REPLACE(REPLACE(REPLACE(LOWER(district),
                'praha',''), 'prague',''), ' ',''), ''), 'Unknown') AS district,
       TRY_CONVERT(DATE, signup_date) AS signup_date
INTO clean.customers
FROM numbered
WHERE rn = 1;

-- Products: give the price a number type
SELECT product_id, product_name, category, TRY_CONVERT(DECIMAL(10,2), list_price) AS list_price
INTO clean.products
FROM raw.products;

-- Orders: remove duplicates, fix both date formats, fix status, remove impossible times
WITH numbered AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY ordered_at) AS rn
    FROM raw.orders
),
iso_dates AS (
    -- Czech dates dd.mm.yyyy are rebuilt as yyyy-mm-dd. Same rule for all 3 date columns.
    SELECT order_id, customer_id, status, rating,
           CASE WHEN ordered_at LIKE '__.__.____%'
                THEN SUBSTRING(ordered_at,7,4)+'-'+SUBSTRING(ordered_at,4,2)+'-'+LEFT(ordered_at,2)+SUBSTRING(ordered_at,11,6)
                ELSE ordered_at END AS ordered_at,
           CASE WHEN promised_at LIKE '__.__.____%'
                THEN SUBSTRING(promised_at,7,4)+'-'+SUBSTRING(promised_at,4,2)+'-'+LEFT(promised_at,2)+SUBSTRING(promised_at,11,6)
                ELSE promised_at END AS promised_at,
           CASE WHEN delivered_at LIKE '__.__.____%'
                THEN SUBSTRING(delivered_at,7,4)+'-'+SUBSTRING(delivered_at,4,2)+'-'+LEFT(delivered_at,2)+SUBSTRING(delivered_at,11,6)
                ELSE delivered_at END AS delivered_at
    FROM numbered
    WHERE rn = 1
),
typed AS (
    -- now give every column its real data type
    SELECT order_id, customer_id,
           TRY_CONVERT(DATETIME2(0), ordered_at)   AS ordered_at,
           TRY_CONVERT(DATETIME2(0), promised_at)  AS promised_at,
           TRY_CONVERT(DATETIME2(0), NULLIF(delivered_at, '')) AS delivered_at,
           CASE WHEN LOWER(TRIM(status)) = 'delivered' THEN 'Delivered' ELSE 'Cancelled' END AS status,
           TRY_CONVERT(INT, NULLIF(rating, '')) AS rating
    FROM iso_dates
)
SELECT order_id, customer_id, ordered_at, promised_at,
       -- delivered before it was ordered is impossible, so we do not trust it
       CASE WHEN delivered_at >= ordered_at THEN delivered_at END AS delivered_at,
       status, rating
INTO clean.orders
FROM typed;

-- Order items: remove duplicates, fix price text, remove bad quantity and orphan rows
WITH numbered AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY order_id, product_id ORDER BY quantity) AS rn
    FROM raw.order_items
)
SELECT n.order_id, n.product_id,
       TRY_CONVERT(INT, n.quantity) AS quantity,
       TRY_CONVERT(DECIMAL(10,2), TRIM(REPLACE(REPLACE(n.unit_price, N'Kč', ''), ',', '.'))) AS unit_price
INTO clean.order_items
FROM numbered AS n
INNER JOIN clean.orders AS o ON o.order_id = n.order_id
WHERE n.rn = 1 AND TRY_CONVERT(INT, n.quantity) > 0;
GO

-- PROOF that cleaning worked: all three numbers must be 0
SELECT (SELECT COUNT(*) - COUNT(DISTINCT order_id) FROM clean.orders)      AS duplicate_orders,
       (SELECT COUNT(*) FROM clean.orders WHERE ordered_at IS NULL)        AS broken_dates,
       (SELECT COUNT(*) FROM clean.order_items WHERE unit_price IS NULL)   AS broken_prices;
