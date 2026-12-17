
/* ================================================================
   STEP 2: DATA PROFILING
   Database: FreshBoxDB

   PURPOSE:
   Examine the quality and condition of raw datasets before
   performing data cleaning and analysis.

   WHY IS THIS STEP IMPORTANT?
   Data profiling helps us understand whether the data is complete,
   consistent, correctly formatted and logically reliable.

   We investigate potential problems before making any changes
   to the original raw data.

   ================================================================
   CHECKS PERFORMED:

   1. DATASET SIZE
      Check the total number of records in each table to understand
      the size of the datasets and identify possible loading issues.

   2. DUPLICATE RECORDS
      Check whether primary identifiers appear more than once.
      Also investigate repeated product entries within an order.

   3. MISSING VALUES
      Identify NULL, empty and whitespace-only values across
      important columns in all four tables.

   4. SPELLING AND TEXT INCONSISTENCIES
      Investigate inconsistent capitalisation, spelling and spacing
      in categorical columns such as district, category and status.

   5. INCORRECT DATA FORMATS
      Investigate inconsistent date formats and values that cannot
      be converted into their expected numeric or date types.

   6. INVALID OR IMPOSSIBLE VALUES
      Identify logically invalid values such as zero or negative
      quantities and ratings outside the expected range.

   7. BROKEN TABLE RELATIONSHIPS
      Check whether foreign keys in child tables refer to records
      that actually exist in their corresponding parent tables.

   IMPORTANT:
   This script only investigates data quality.
   It does not modify, delete or clean the original raw data.

   ================================================================ */


USE FreshBoxDB;
GO


/* ================================================================
   1. DATASET SIZE

   WHAT ARE WE CHECKING?
   Count the total records in each of the four raw tables.

   WHY?
   Helps us understand the size of each dataset and investigate
   whether records might have been missed during data loading.

   TABLES:
   customers, products, orders, order_items
   ================================================================ */

SELECT 'customers' AS table_name, COUNT(*) AS total_rows
FROM raw.customers

UNION ALL

SELECT 'products', COUNT(*)
FROM raw.products

UNION ALL

SELECT 'orders', COUNT(*)
FROM raw.orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM raw.order_items;


/* ================================================================
   2. DUPLICATE RECORDS

   WHAT ARE WE CHECKING?
   Check whether unique identifiers appear multiple times.

   WHY?
   Each customer, product and order should have its own unique ID.
   Duplicates can cause incorrect customer counts, product counts
   and sales calculations.

   We also investigate repeated product entries within the same
   order. These require further investigation based on business rules.

   TABLES:
   customers, products, orders, order_items
   ================================================================ */

-- Check duplicate customer IDs
SELECT customer_id, COUNT(*) AS copies
FROM raw.customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- Check duplicate product IDs
SELECT product_id, COUNT(*) AS copies
FROM raw.products
GROUP BY product_id
HAVING COUNT(*) > 1;


-- Check duplicate order IDs
SELECT order_id, COUNT(*) AS copies
FROM raw.orders
GROUP BY order_id
HAVING COUNT(*) > 1;


-- Check repeated products within the same order
-- A combination of order_id and product_id may be expected
-- to appear only once, depending on the business rules.
SELECT
    order_id,
    product_id,
    COUNT(*) AS copies
FROM raw.order_items
GROUP BY order_id, product_id
HAVING COUNT(*) > 1;


/* ================================================================
   3. MISSING VALUES

   WHAT ARE WE CHECKING?
   Identify columns containing NULL, empty strings or values
   consisting only of spaces.

   WHY?
   Missing information can affect calculations, customer analysis,
   sales reporting and relationships between tables.

   IMPORTANT:
   Some missing values may be acceptable. For example, a customer
   rating may be optional, and an undelivered order may not yet
   have a delivery timestamp.

   TABLES:
   customers, products, orders, order_items
   ================================================================ */


-- CUSTOMERS: Check missing values in customer information

SELECT
    SUM(CASE WHEN customer_id IS NULL
        OR LTRIM(RTRIM(customer_id)) = '' THEN 1 ELSE 0 END)
        AS missing_customer_id,

    SUM(CASE WHEN district IS NULL
        OR LTRIM(RTRIM(district)) = '' THEN 1 ELSE 0 END)
        AS missing_district,

    SUM(CASE WHEN signup_date IS NULL
        OR LTRIM(RTRIM(signup_date)) = '' THEN 1 ELSE 0 END)
        AS missing_signup_date

FROM raw.customers;


-- PRODUCTS: Check missing product information

SELECT
    SUM(CASE WHEN product_id IS NULL
        OR LTRIM(RTRIM(product_id)) = '' THEN 1 ELSE 0 END)
        AS missing_product_id,

    SUM(CASE WHEN product_name IS NULL
        OR LTRIM(RTRIM(product_name)) = '' THEN 1 ELSE 0 END)
        AS missing_product_name,

    SUM(CASE WHEN category IS NULL
        OR LTRIM(RTRIM(category)) = '' THEN 1 ELSE 0 END)
        AS missing_category,

    SUM(CASE WHEN list_price IS NULL
        OR LTRIM(RTRIM(list_price)) = '' THEN 1 ELSE 0 END)
        AS missing_list_price

FROM raw.products;


-- ORDERS: Check missing order information

SELECT
    SUM(CASE WHEN order_id IS NULL
        OR LTRIM(RTRIM(order_id)) = '' THEN 1 ELSE 0 END)
        AS missing_order_id,

    SUM(CASE WHEN customer_id IS NULL
        OR LTRIM(RTRIM(customer_id)) = '' THEN 1 ELSE 0 END)
        AS missing_customer_id,

    SUM(CASE WHEN ordered_at IS NULL
        OR LTRIM(RTRIM(ordered_at)) = '' THEN 1 ELSE 0 END)
        AS missing_ordered_at,

    SUM(CASE WHEN promised_at IS NULL
        OR LTRIM(RTRIM(promised_at)) = '' THEN 1 ELSE 0 END)
        AS missing_promised_at,

    SUM(CASE WHEN delivered_at IS NULL
        OR LTRIM(RTRIM(delivered_at)) = '' THEN 1 ELSE 0 END)
        AS missing_delivered_at,

    SUM(CASE WHEN status IS NULL
        OR LTRIM(RTRIM(status)) = '' THEN 1 ELSE 0 END)
        AS missing_status,

    SUM(CASE WHEN rating IS NULL
        OR LTRIM(RTRIM(rating)) = '' THEN 1 ELSE 0 END)
        AS missing_rating

FROM raw.orders;


-- ORDER ITEMS: Check missing product and order information

SELECT
    SUM(CASE WHEN order_id IS NULL
        OR LTRIM(RTRIM(order_id)) = '' THEN 1 ELSE 0 END)
        AS missing_order_id,

    SUM(CASE WHEN product_id IS NULL
        OR LTRIM(RTRIM(product_id)) = '' THEN 1 ELSE 0 END)
        AS missing_product_id,

    SUM(CASE WHEN quantity IS NULL
        OR LTRIM(RTRIM(quantity)) = '' THEN 1 ELSE 0 END)
        AS missing_quantity,

    SUM(CASE WHEN unit_price IS NULL
        OR LTRIM(RTRIM(unit_price)) = '' THEN 1 ELSE 0 END)
        AS missing_unit_price

FROM raw.order_items;


/* ================================================================
   4. SPELLING AND TEXT INCONSISTENCIES

   WHAT ARE WE CHECKING?
   Investigate different ways of writing the same information.

   WHY?
   Inconsistent spelling, capitalisation and spacing can split
   one actual category into several groups during analysis.

   EXAMPLES:
   Praha 1, PRAHA 1, Praha1, Prague 1.

   COLLATE Latin1_General_CS_AS:
   Uses case-sensitive and accent-sensitive comparison rules,
   allowing differently capitalised values to be distinguished.

   TABLES:
   customers, products, orders

   NOTE:
   These queries help identify inconsistencies. They do not
   automatically determine which spelling is correct.
   ================================================================ */


-- CUSTOMERS: Investigate district variations
SELECT
    district COLLATE Latin1_General_CS_AS AS district,
    COUNT(*) AS total
FROM raw.customers
GROUP BY district COLLATE Latin1_General_CS_AS
ORDER BY district;


-- PRODUCTS: Investigate category variations
SELECT
    category COLLATE Latin1_General_CS_AS AS category,
    COUNT(*) AS total
FROM raw.products
GROUP BY category COLLATE Latin1_General_CS_AS
ORDER BY category;


-- ORDERS: Investigate order status variations
SELECT
    status COLLATE Latin1_General_CS_AS AS status,
    COUNT(*) AS total
FROM raw.orders
GROUP BY status COLLATE Latin1_General_CS_AS
ORDER BY status;


/* ================================================================
   5. INCORRECT DATA FORMATS

   WHAT ARE WE CHECKING?
   Investigate whether date and price values follow expected formats
   and can be converted into their appropriate data types.

   WHY?
   Inconsistent dates can affect delivery-time calculations,
   while invalid prices can affect revenue calculations.

   DATE COLUMNS:
   customers.signup_date
   orders.ordered_at
   orders.promised_at
   orders.delivered_at

   PRICE COLUMNS:
   products.list_price
   order_items.unit_price

   NOTE:
   Date styles 104 and 105 represent dd.mm.yyyy and dd-mm-yyyy.
   We also investigate mixed decimal separators in prices.
   ================================================================ */


-- CUSTOMERS: Investigate signup date formats
SELECT signup_date, COUNT(*) AS total
FROM raw.customers
GROUP BY signup_date
ORDER BY signup_date;


-- ORDERS: Investigate order date formats
SELECT ordered_at, COUNT(*) AS total
FROM raw.orders
GROUP BY ordered_at;


-- ORDERS: Investigate promised delivery date formats
SELECT promised_at, COUNT(*) AS total
FROM raw.orders
GROUP BY promised_at;


-- ORDERS: Investigate actual delivery date formats
SELECT delivered_at, COUNT(*) AS total
FROM raw.orders
GROUP BY delivered_at;


-- ORDERS: Identify ordered_at values that cannot be converted
-- using either of the two expected date styles.
SELECT TOP 20 ordered_at
FROM raw.orders
WHERE NULLIF(LTRIM(RTRIM(ordered_at)), '') IS NOT NULL
  AND TRY_CONVERT(DATETIME2, ordered_at, 104) IS NULL
  AND TRY_CONVERT(DATETIME2, ordered_at, 105) IS NULL;


-- PRODUCTS: Identify invalid list prices
SELECT TOP 20 list_price
FROM raw.products
WHERE NULLIF(LTRIM(RTRIM(list_price)), '') IS NOT NULL
  AND TRY_CONVERT(DECIMAL(10,2),
      REPLACE(LTRIM(RTRIM(list_price)), ',', '.')) IS NULL;


-- ORDER ITEMS: Identify invalid unit prices
SELECT TOP 20 unit_price
FROM raw.order_items
WHERE NULLIF(LTRIM(RTRIM(unit_price)), '') IS NOT NULL
  AND TRY_CONVERT(DECIMAL(10,2),
      REPLACE(LTRIM(RTRIM(unit_price)), ',', '.')) IS NULL;


/* ================================================================
   6. INVALID OR IMPOSSIBLE VALUES

   WHAT ARE WE CHECKING?
   Identify values that cannot be considered logically valid
   according to the expected business rules.

   WHY?
   Invalid quantities, prices and ratings can distort sales,
   revenue and customer satisfaction analysis.

   CHECKS:
   - Zero or negative quantities.
   - Non-numeric quantities.
   - Zero or negative product prices.
   - Ratings outside the expected 1–5 range.

   NOTE:
   These are preliminary business-rule checks. A suspicious value
   should be investigated before deciding whether it is an error.
   ================================================================ */


-- ORDER ITEMS: Find quantities that are not valid integers
SELECT COUNT(*) AS non_numeric_quantities
FROM raw.order_items
WHERE NULLIF(LTRIM(RTRIM(quantity)), '') IS NOT NULL
  AND TRY_CONVERT(INT, quantity) IS NULL;


-- ORDER ITEMS: Find zero or negative quantities
SELECT COUNT(*) AS bad_quantity
FROM raw.order_items
WHERE TRY_CONVERT(INT, quantity) <= 0;


-- PRODUCTS: Find zero or negative list prices
SELECT COUNT(*) AS invalid_list_prices
FROM raw.products
WHERE TRY_CONVERT(
    DECIMAL(10,2),
    REPLACE(LTRIM(RTRIM(list_price)), ',', '.')
) <= 0;


-- ORDER ITEMS: Find zero or negative unit prices
SELECT COUNT(*) AS invalid_unit_prices
FROM raw.order_items
WHERE TRY_CONVERT(
    DECIMAL(10,2),
    REPLACE(LTRIM(RTRIM(unit_price)), ',', '.')
) <= 0;


-- ORDERS: Find ratings outside the expected 1–5 range
SELECT COUNT(*) AS invalid_ratings
FROM raw.orders
WHERE NULLIF(LTRIM(RTRIM(rating)), '') IS NOT NULL
  AND (
      TRY_CONVERT(INT, rating) IS NULL
      OR TRY_CONVERT(INT, rating) NOT BETWEEN 1 AND 5
  );


/* ================================================================
   7. BROKEN TABLE RELATIONSHIPS

   WHAT ARE WE CHECKING?
   Investigate whether records in child tables refer to existing
   records in their corresponding parent tables.

   WHY?
   Broken relationships can cause incorrect customer, product
   and order analysis.

   RELATIONSHIPS:
   orders.customer_id -> customers.customer_id
   order_items.order_id -> orders.order_id
   order_items.product_id -> products.product_id

   NOTE:
   These checks identify unmatched non-NULL foreign keys.
   Missing foreign keys are already investigated in Check 3.
   ================================================================ */


-- ORDERS: Find orders referring to customers that do not exist
SELECT COUNT(*) AS orphan_customer_orders
FROM raw.orders AS o
LEFT JOIN raw.customers AS c
    ON o.customer_id = c.customer_id
WHERE o.customer_id IS NOT NULL
  AND LTRIM(RTRIM(o.customer_id)) <> ''
  AND c.customer_id IS NULL;


-- ORDER ITEMS: Find items referring to orders that do not exist
SELECT COUNT(*) AS orphan_order_items
FROM raw.order_items AS i
LEFT JOIN raw.orders AS o
    ON i.order_id = o.order_id
WHERE i.order_id IS NOT NULL
  AND LTRIM(RTRIM(i.order_id)) <> ''
  AND o.order_id IS NULL;


-- ORDER ITEMS: Find items referring to products that do not exist
SELECT COUNT(*) AS orphan_product_items
FROM raw.order_items AS i
LEFT JOIN raw.products AS p
    ON i.product_id = p.product_id
WHERE i.product_id IS NOT NULL
  AND LTRIM(RTRIM(i.product_id)) <> ''
  AND p.product_id IS NULL;


/* ================================================================
   END OF STEP 2: DATA PROFILING

   RESULTS:
   The queries above help identify potential data-quality issues
   across all four raw datasets.

   NEXT STEP:
   Review the profiling results, investigate suspicious values
   and decide which issues require cleaning.

   Original raw data remains unchanged.
   ================================================================ */
