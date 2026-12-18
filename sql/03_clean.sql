
/*
===============================================================================
SCRIPT:         03_clean_data.sql
DATABASE:       FreshBoxDB
PURPOSE:        Create cleaned and validated analytical tables.

SOURCE:
    raw.customers
    raw.products
    raw.orders
    raw.order_items

OUTPUT:
    clean.customers
    clean.products
    clean.orders
    clean.order_items
    clean.order_items_exceptions

IMPORTANT:
    1. Raw tables are never modified.
    2. Exact duplicate records are removed.
    3. Known formatting inconsistencies are standardized.
    4. Invalid delivery timestamps are set to NULL and flagged.
    5. Negative quantities are separated from standard sales data.
    6. Original records remain available in the raw schema.

SQL SERVER REQUIREMENT:
    SQL Server 2017 or later (for TRIM).

===============================================================================
*/


/*=============================================================================
  1. PREPARATION
=============================================================================*/

USE FreshBoxDB;
GO

-- Re-create the clean tables when this script is run again.
-- This does not affect the original raw tables.

IF OBJECT_ID('clean.order_items_exceptions', 'U') IS NOT NULL
    DROP TABLE clean.order_items_exceptions;

IF OBJECT_ID('clean.order_items', 'U') IS NOT NULL
    DROP TABLE clean.order_items;

IF OBJECT_ID('clean.orders', 'U') IS NOT NULL
    DROP TABLE clean.orders;

IF OBJECT_ID('clean.products', 'U') IS NOT NULL
    DROP TABLE clean.products;

IF OBJECT_ID('clean.customers', 'U') IS NOT NULL
    DROP TABLE clean.customers;
GO


/*=============================================================================
  2. CLEAN CUSTOMERS
=============================================================================*/

-- Business purpose:
-- Prepare a unique customer record with standardized district names.
--
-- Cleaning decisions:
--   - Remove exact duplicate records.
--   - Trim unnecessary whitespace.
--   - Standardize known Praha/Prague district variations.
--   - Preserve missing districts as NULL.
--   - Convert signup_date into DATE.
--
-- District examples:
--   Praha 1  -> Praha 1
--   Prague 1 -> Praha 1
--   Praha1   -> Praha 1

WITH distinct_customers AS
(
    SELECT DISTINCT
        TRIM(customer_id) AS customer_id,
        TRIM(district) AS district,
        TRIM(signup_date) AS signup_date
    FROM raw.customers
),
normalized_customers AS
(
    SELECT
        customer_id,
        district,
        LOWER(REPLACE(district, ' ', '')) AS normalized_district,
        signup_date
    FROM distinct_customers
)
SELECT
    customer_id,

    CASE
        WHEN district IS NULL OR district = ''
            THEN NULL

        WHEN normalized_district IN
        (
            'praha1', 'praha2', 'praha3', 'praha4', 'praha5',
            'praha6', 'praha7', 'praha8', 'praha9', 'praha10',
            'prague1', 'prague2', 'prague3', 'prague4', 'prague5',
            'prague6', 'prague7', 'prague8', 'prague9', 'prague10'
        )
        THEN CONCAT
        (
            'Praha ',
            CASE
                WHEN REPLACE(normalized_district, 'prague', 'praha') = 'praha10'
                    THEN '10'
                ELSE RIGHT(normalized_district, 1)
            END
        )

        -- Preserve unexpected district values for later review.
        ELSE district
    END AS district,

    TRY_CONVERT(DATE, NULLIF(signup_date, ''), 23) AS signup_date

INTO clean.customers
FROM normalized_customers;
GO


/*=============================================================================
  3. CLEAN PRODUCTS
=============================================================================*/

-- Business purpose:
-- Prepare a unique and consistently formatted product catalogue.
--
-- Cleaning decisions:
--   - Remove exact duplicate records.
--   - Trim product identifiers and names.
--   - Preserve the existing product categories.
--   - Convert list_price into DECIMAL(10,2).
--   - Replace decimal commas with decimal points.

WITH distinct_products AS
(
    SELECT DISTINCT
        TRIM(product_id) AS product_id,
        TRIM(product_name) AS product_name,
        TRIM(category) AS category,
        TRIM(list_price) AS list_price
    FROM raw.products
)
SELECT
    product_id,
    product_name,
    category,

    TRY_CONVERT
    (
        DECIMAL(10,2),
        REPLACE(list_price, ',', '.')
    ) AS list_price

INTO clean.products
FROM distinct_products;
GO


/*=============================================================================
  4. CLEAN ORDERS
=============================================================================*/

-- Business purpose:
-- Prepare standardized order records for customer and delivery analysis.
--
-- Cleaning decisions:
--   - Remove exact duplicate records.
--   - Standardize order statuses.
--   - Convert mixed Czech and ISO timestamps into DATETIME2.
--   - Preserve missing ratings as NULL.
--   - Convert ratings into integers.
--   - Set impossible delivery timestamps to NULL.
--   - Add a flag identifying invalid delivery timestamps.
--
-- Date formats:
--   Czech: dd.mm.yyyy hh:mm  (style 104)
--   ISO:   yyyy-mm-dd hh:mm  (style 120)
--
-- Delivery timestamp issue:
--   63 distinct orders have a delivery timestamp 30 minutes
--   before their order timestamp.
--
--   We do not add 30 minutes or invent replacement timestamps.
--   The affected timestamps are set to NULL and flagged.
--   Their order status remains Delivered.

WITH distinct_orders AS
(
    SELECT DISTINCT
        TRIM(order_id) AS order_id,
        TRIM(customer_id) AS customer_id,
        TRIM(ordered_at) AS ordered_at,
        TRIM(promised_at) AS promised_at,
        TRIM(delivered_at) AS delivered_at,
        TRIM(status) AS status,
        TRIM(rating) AS rating
    FROM raw.orders
),
converted_orders AS
(
    SELECT
        order_id,
        customer_id,

        COALESCE
        (
            TRY_CONVERT(DATETIME2(0), ordered_at, 104),
            TRY_CONVERT(DATETIME2(0), ordered_at, 120)
        ) AS ordered_at,

        COALESCE
        (
            TRY_CONVERT(DATETIME2(0), promised_at, 104),
            TRY_CONVERT(DATETIME2(0), promised_at, 120)
        ) AS promised_at,

        COALESCE
        (
            TRY_CONVERT(DATETIME2(0), NULLIF(delivered_at, ''), 104),
            TRY_CONVERT(DATETIME2(0), NULLIF(delivered_at, ''), 120)
        ) AS delivered_at,

        CASE LOWER(status)
            WHEN 'delivered' THEN 'Delivered'
            WHEN 'cancelled' THEN 'Cancelled'
            WHEN 'canceled' THEN 'Cancelled'
            ELSE status
        END AS status,

        TRY_CONVERT(INT, NULLIF(rating, '')) AS rating

    FROM distinct_orders
)
SELECT
    order_id,
    customer_id,
    ordered_at,
    promised_at,

    CASE
        WHEN delivered_at < ordered_at THEN NULL
        ELSE delivered_at
    END AS delivered_at,

    status,
    rating,

    CAST
    (
        CASE
            WHEN delivered_at < ordered_at THEN 1
            ELSE 0
        END
        AS BIT
    ) AS delivery_timestamp_issue

INTO clean.orders
FROM converted_orders;
GO


/*=============================================================================
  5. CLEAN ORDER ITEMS
=============================================================================*/

-- Business purpose:
-- Prepare reliable positive-quantity order items for standard sales analysis.
--
-- Cleaning decisions:
--   - Remove exact duplicate line-item records.
--   - Trim identifiers and text values.
--   - Convert quantity into INT.
--   - Convert unit_price into DECIMAL(10,2).
--   - Normalize decimal commas.
--   - Remove the Kč currency suffix.
--   - Include only positive quantities in the standard sales table.
--
-- Negative quantities:
--   These records are not automatically classified as returns.
--   They are retained separately in clean.order_items_exceptions.

WITH distinct_order_items AS
(
    SELECT DISTINCT
        TRIM(order_id) AS order_id,
        TRIM(product_id) AS product_id,
        TRIM(quantity) AS quantity,
        TRIM(unit_price) AS unit_price
    FROM raw.order_items
),
converted_order_items AS
(
    SELECT
        order_id,
        product_id,

        TRY_CONVERT(INT, quantity) AS quantity,

        TRY_CONVERT
        (
            DECIMAL(10,2),
            REPLACE
            (
                TRIM(REPLACE(unit_price, N'Kč', '')),
                ',',
                '.'
            )
        ) AS unit_price

    FROM distinct_order_items
)
SELECT
    order_id,
    product_id,
    quantity,
    unit_price

INTO clean.order_items
FROM converted_order_items
WHERE quantity > 0;
GO


/*=============================================================================
  6. RETAIN EXCLUDED NEGATIVE-QUANTITY RECORDS
=============================================================================*/

-- Business purpose:
-- Preserve negative-quantity records excluded from standard sales analysis.
--
-- Why keep them?
--   They may represent returns, adjustments, or another transaction type.
--   The available dataset does not provide enough information to determine
--   their exact meaning.
--
-- Keeping them separately makes the exclusion transparent and reversible.

WITH distinct_order_items AS
(
    SELECT DISTINCT
        TRIM(order_id) AS order_id,
        TRIM(product_id) AS product_id,
        TRIM(quantity) AS quantity,
        TRIM(unit_price) AS unit_price
    FROM raw.order_items
),
converted_order_items AS
(
    SELECT
        order_id,
        product_id,

        TRY_CONVERT(INT, quantity) AS quantity,

        TRY_CONVERT
        (
            DECIMAL(10,2),
            REPLACE
            (
                TRIM(REPLACE(unit_price, N'Kč', '')),
                ',',
                '.'
            )
        ) AS unit_price

    FROM distinct_order_items
)
SELECT
    order_id,
    product_id,
    quantity,
    unit_price,

    CAST
    (
        'Negative quantity; excluded from standard sales analysis.'
        AS NVARCHAR(200)
    ) AS rejection_reason

INTO clean.order_items_exceptions
FROM converted_order_items
WHERE quantity < 0;
GO


/*=============================================================================
  7. ADD PRIMARY KEYS
=============================================================================*/

-- Primary keys ensure that each customer, product, and order
-- has a unique identifier in the cleaned dataset.

ALTER TABLE clean.customers
ADD CONSTRAINT PK_clean_customers
PRIMARY KEY (customer_id);

ALTER TABLE clean.products
ADD CONSTRAINT PK_clean_products
PRIMARY KEY (product_id);

ALTER TABLE clean.orders
ADD CONSTRAINT PK_clean_orders
PRIMARY KEY (order_id);
GO


/*=============================================================================
  8. ADD FOREIGN KEYS
=============================================================================*/

-- Foreign keys enforce valid relationships between cleaned tables.
--
-- Orders must reference an existing customer.
-- Order items must reference an existing order and product.

ALTER TABLE clean.orders
ADD CONSTRAINT FK_clean_orders_customers
FOREIGN KEY (customer_id)
REFERENCES clean.customers(customer_id);

ALTER TABLE clean.order_items
ADD CONSTRAINT FK_clean_order_items_orders
FOREIGN KEY (order_id)
REFERENCES clean.orders(order_id);

ALTER TABLE clean.order_items
ADD CONSTRAINT FK_clean_order_items_products
FOREIGN KEY (product_id)
REFERENCES clean.products(product_id);

ALTER TABLE clean.order_items_exceptions
ADD CONSTRAINT FK_clean_exceptions_orders
FOREIGN KEY (order_id)
REFERENCES clean.orders(order_id);

ALTER TABLE clean.order_items_exceptions
ADD CONSTRAINT FK_clean_exceptions_products
FOREIGN KEY (product_id)
REFERENCES clean.products(product_id);
GO


/*=============================================================================
  9. FINAL VALIDATION
=============================================================================*/


/*-----------------------------------------------------------------------------
  9.1 Compare raw and cleaned record counts.
-----------------------------------------------------------------------------*/

SELECT
    'customers' AS table_name,
    (SELECT COUNT(*) FROM raw.customers) AS raw_records,
    (SELECT COUNT(*) FROM clean.customers) AS clean_records

UNION ALL

SELECT
    'products',
    (SELECT COUNT(*) FROM raw.products),
    (SELECT COUNT(*) FROM clean.products)

UNION ALL

SELECT
    'orders',
    (SELECT COUNT(*) FROM raw.orders),
    (SELECT COUNT(*) FROM clean.orders)

UNION ALL

SELECT
    'order_items',
    (SELECT COUNT(*) FROM raw.order_items),
    (SELECT COUNT(*) FROM clean.order_items)

UNION ALL

SELECT
    'order_items_exceptions',
    (SELECT COUNT(*) FROM raw.order_items),
    (SELECT COUNT(*) FROM clean.order_items_exceptions);
GO


/*-----------------------------------------------------------------------------
  9.2 Check for duplicate primary identifiers.
-----------------------------------------------------------------------------*/

SELECT
    'customers' AS table_name,
    COUNT(*) AS duplicate_ids
FROM
(
    SELECT customer_id
    FROM clean.customers
    GROUP BY customer_id
    HAVING COUNT(*) > 1
) AS customer_duplicates

UNION ALL

SELECT
    'products',
    COUNT(*)
FROM
(
    SELECT product_id
    FROM clean.products
    GROUP BY product_id
    HAVING COUNT(*) > 1
) AS product_duplicates

UNION ALL

SELECT
    'orders',
    COUNT(*)
FROM
(
    SELECT order_id
    FROM clean.orders
    GROUP BY order_id
    HAVING COUNT(*) > 1
) AS order_duplicates;
GO


/*-----------------------------------------------------------------------------
  9.3 Validate missing values in cleaned tables.
-----------------------------------------------------------------------------*/

SELECT
    'customers' AS table_name,
    COUNT(*) AS total_records,
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END)
        AS missing_customer_ids,
    SUM(CASE WHEN district IS NULL THEN 1 ELSE 0 END)
        AS missing_districts,
    SUM(CASE WHEN signup_date IS NULL THEN 1 ELSE 0 END)
        AS missing_signup_dates
FROM clean.customers

UNION ALL

SELECT
    'orders',
    COUNT(*),
    SUM(CASE WHEN order_id IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END),
    SUM(CASE WHEN ordered_at IS NULL THEN 1 ELSE 0 END)
FROM clean.orders;
GO


/*-----------------------------------------------------------------------------
  9.4 Validate order timestamps and ratings.
-----------------------------------------------------------------------------*/

SELECT
    COUNT(*) AS total_orders,

    SUM(CASE
        WHEN ordered_at IS NULL THEN 1 ELSE 0
    END) AS missing_order_timestamps,

    SUM(CASE
        WHEN promised_at IS NULL THEN 1 ELSE 0
    END) AS missing_promised_timestamps,

    SUM(CASE
        WHEN delivered_at IS NULL THEN 1 ELSE 0
    END) AS missing_delivery_timestamps,

    SUM(CASE
        WHEN delivered_at < ordered_at THEN 1 ELSE 0
    END) AS impossible_delivery_timestamps,

    SUM(CASE
        WHEN delivery_timestamp_issue = 1 THEN 1 ELSE 0
    END) AS flagged_delivery_timestamp_issues,

    SUM(CASE
        WHEN rating IS NULL THEN 1 ELSE 0
    END) AS missing_ratings,

    SUM(CASE
        WHEN rating IS NOT NULL
         AND rating NOT BETWEEN 1 AND 5
        THEN 1 ELSE 0
    END) AS invalid_ratings

FROM clean.orders;
GO


/*-----------------------------------------------------------------------------
  9.5 Validate cleaned quantities and prices.
-----------------------------------------------------------------------------*/

SELECT
    COUNT(*) AS total_clean_order_items,

    SUM(CASE
        WHEN quantity IS NULL OR quantity <= 0
        THEN 1 ELSE 0
    END) AS invalid_quantities,

    SUM(CASE
        WHEN unit_price IS NULL OR unit_price <= 0
        THEN 1 ELSE 0
    END) AS invalid_unit_prices

FROM clean.order_items;
GO


/*-----------------------------------------------------------------------------
  9.6 Review excluded negative quantities.
-----------------------------------------------------------------------------*/

SELECT
    COUNT(*) AS excluded_negative_quantity_records,
    SUM(ABS(quantity)) AS total_negative_quantity_units
FROM clean.order_items_exceptions;
GO


/*-----------------------------------------------------------------------------
  9.7 Validate relationships after cleaning.
-----------------------------------------------------------------------------*/

SELECT
    'orders -> customers' AS relationship,
    COUNT(*) AS orphan_records
FROM clean.orders AS o
LEFT JOIN clean.customers AS c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
    'order_items -> orders',
    COUNT(*)
FROM clean.order_items AS oi
LEFT JOIN clean.orders AS o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'order_items -> products',
    COUNT(*)
FROM clean.order_items AS oi
LEFT JOIN clean.products AS p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;
GO


/*-----------------------------------------------------------------------------
  9.8 Review delivery timestamp issues.
-----------------------------------------------------------------------------*/

SELECT
    order_id,
    ordered_at,
    promised_at,
    delivered_at,
    status,
    delivery_timestamp_issue
FROM clean.orders
WHERE delivery_timestamp_issue = 1
ORDER BY order_id;
GO


/*
===============================================================================
END OF SCRIPT

The clean schema now contains standardized analytical tables.

The raw schema remains unchanged and provides the original source records.

The exception table retains negative-quantity records excluded from
standard sales analysis.

All final validation queries should be reviewed before proceeding
to exploratory data analysis.
===============================================================================
*/
