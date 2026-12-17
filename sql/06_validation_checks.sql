
/*
=========================================================
CommerceScope - Final Dashboard Validation
Database: FreshBoxDB

Purpose:
Recalculate important dashboard metrics directly
from the database and check data quality.

READ ONLY: No data or views are modified.
=========================================================
*/

USE FreshBoxDB;
GO

/* =====================================================
   1. SALES VALIDATION
===================================================== */

-- 1.1 Total Revenue, Delivered Orders and AOV

SELECT
    (SELECT SUM(revenue)
     FROM dbo.vw_sales) AS total_revenue,

    (SELECT COUNT(DISTINCT order_id)
     FROM dbo.vw_orders
     WHERE status = 'Delivered') AS delivered_orders,

    (SELECT SUM(revenue)
     FROM dbo.vw_sales)
    /
    NULLIF(
        (SELECT COUNT(DISTINCT order_id)
         FROM dbo.vw_orders
         WHERE status = 'Delivered'), 0
    ) AS average_order_value;


-- 1.2 Monthly Revenue and Delivered Orders

SELECT
    YEAR(o.ordered_at) AS order_year,
    MONTH(o.ordered_at) AS order_month,
    COUNT(DISTINCT o.order_id) AS delivered_orders,
    SUM(s.revenue) AS monthly_revenue

FROM dbo.vw_orders o
LEFT JOIN dbo.vw_sales s
    ON o.order_id = s.order_id

WHERE o.status = 'Delivered'

GROUP BY
    YEAR(o.ordered_at),
    MONTH(o.ordered_at)

ORDER BY
    order_year,
    order_month;


-- 1.3 Revenue by Category

SELECT
    category,
    SUM(revenue) AS category_revenue

FROM dbo.vw_sales

GROUP BY category

ORDER BY category_revenue DESC;


-- 1.4 Product Metrics

SELECT
    COUNT(DISTINCT product_name) AS active_products,
    SUM(quantity) AS total_units_sold,
    SUM(revenue) / NULLIF(COUNT(DISTINCT product_name), 0)
        AS average_revenue_per_product

FROM dbo.vw_sales;


-- 1.5 Top 10 Products by Revenue

SELECT TOP 10
    product_name,
    SUM(revenue) AS product_revenue

FROM dbo.vw_sales

GROUP BY product_name

ORDER BY product_revenue DESC;


/* =====================================================
   2. DELIVERY VALIDATION
===================================================== */

-- 2.1 Delivery Counts and Rates

SELECT
    COUNT(DISTINCT CASE
        WHEN status = 'Delivered' THEN order_id
    END) AS delivered_orders,

    COUNT(DISTINCT CASE
        WHEN status = 'Delivered' AND is_late = 1
        THEN order_id
    END) AS late_orders,

    COUNT(DISTINCT CASE
        WHEN status = 'Delivered' AND is_late = 0
        THEN order_id
    END) AS on_time_orders,

    COUNT(DISTINCT CASE
        WHEN status = 'Delivered' AND is_late IS NULL
        THEN order_id
    END) AS unclassified_orders,

    COUNT(DISTINCT CASE
        WHEN status = 'Delivered' AND is_late = 1
        THEN order_id
    END) * 100.0
    /
    NULLIF(COUNT(DISTINCT CASE
        WHEN status = 'Delivered' AND is_late IN (0,1)
        THEN order_id
    END), 0) AS late_delivery_rate

FROM dbo.vw_orders;


-- 2.2 Average Delivery Delay

SELECT
    AVG(
        CAST(
            DATEDIFF(MINUTE, promised_at, delivered_at)
            AS DECIMAL(10,2)
        )
    ) AS average_delay_minutes

FROM dbo.vw_orders

WHERE status = 'Delivered'
  AND is_late = 1;


-- 2.3 Average Rating by Delivery Performance

SELECT
    CASE
        WHEN is_late = 1 THEN 'Late'
        WHEN is_late = 0 THEN 'On-Time'
        ELSE 'Unknown'
    END AS delivery_performance,

    COUNT(rating) AS rated_orders,
    AVG(CAST(rating AS DECIMAL(10,2))) AS average_rating

FROM dbo.vw_orders

WHERE status = 'Delivered'

GROUP BY
    CASE
        WHEN is_late = 1 THEN 'Late'
        WHEN is_late = 0 THEN 'On-Time'
        ELSE 'Unknown'
    END;


-- 2.4 Late Delivery Rate by District

SELECT
    COALESCE(district, 'Unknown') AS district,

    COUNT(DISTINCT order_id) AS assessable_orders,

    COUNT(DISTINCT CASE
        WHEN is_late = 1 THEN order_id
    END) AS late_orders,

    COUNT(DISTINCT CASE
        WHEN is_late = 1 THEN order_id
    END) * 100.0
    /
    NULLIF(COUNT(DISTINCT order_id), 0) AS late_rate

FROM dbo.vw_orders

WHERE status = 'Delivered'
  AND is_late IN (0,1)

GROUP BY COALESCE(district, 'Unknown')

HAVING COUNT(DISTINCT order_id) >= 30

ORDER BY late_rate DESC;


-- 2.5 Late Delivery Rate by Time Slot

SELECT
    time_slot,

    COUNT(DISTINCT order_id) AS assessable_orders,

    COUNT(DISTINCT CASE
        WHEN is_late = 1 THEN order_id
    END) * 100.0
    /
    NULLIF(COUNT(DISTINCT order_id), 0) AS late_rate

FROM dbo.vw_orders

WHERE status = 'Delivered'
  AND is_late IN (0,1)

GROUP BY time_slot

HAVING COUNT(DISTINCT order_id) >= 30

ORDER BY late_rate DESC;


/* =====================================================
   3. CUSTOMER VALIDATION
===================================================== */

-- 3.1 Customer Counts and Repeat Purchase Rate

SELECT
    COUNT(*) AS eligible_customers,

    SUM(CASE
        WHEN came_back = 1 THEN 1 ELSE 0
    END) AS returning_customers,

    SUM(CASE
        WHEN came_back = 0 THEN 1 ELSE 0
    END) AS non_returning_customers,

    SUM(CASE
        WHEN came_back = 1 THEN 1 ELSE 0
    END) * 100.0
    /
    NULLIF(COUNT(*), 0) AS repeat_purchase_rate

FROM dbo.vw_first_order;


-- 3.2 Repeat Purchase Rate by First Delivery Performance

SELECT
    CASE
        WHEN first_order_late = 1 THEN 'Late'
        WHEN first_order_late = 0 THEN 'On-Time'
        ELSE 'Unknown'
    END AS first_delivery_performance,

    COUNT(*) AS eligible_customers,

    SUM(CASE
        WHEN came_back = 1 THEN 1 ELSE 0
    END) AS returning_customers,

    SUM(CASE
        WHEN came_back = 1 THEN 1 ELSE 0
    END) * 100.0
    /
    NULLIF(COUNT(*), 0) AS repeat_purchase_rate

FROM dbo.vw_first_order

GROUP BY
    CASE
        WHEN first_order_late = 1 THEN 'Late'
        WHEN first_order_late = 0 THEN 'On-Time'
        ELSE 'Unknown'
    END;


/* =====================================================
   4. IMPORTANT DATA QUALITY CHECKS
===================================================== */

-- 4.1 Duplicate Order IDs

SELECT
    order_id,
    COUNT(*) AS record_count

FROM dbo.vw_orders

GROUP BY order_id

HAVING COUNT(*) > 1;


-- 4.2 Duplicate Customer IDs

SELECT
    customer_id,
    COUNT(*) AS record_count

FROM dbo.vw_first_order

GROUP BY customer_id

HAVING COUNT(*) > 1;


-- 4.3 Revenue Reconciliation

SELECT
    (SELECT SUM(revenue)
     FROM dbo.vw_sales) AS total_revenue,

    (SELECT SUM(category_revenue)
     FROM
     (
         SELECT SUM(revenue) AS category_revenue
         FROM dbo.vw_sales
         GROUP BY category
     ) c) AS category_revenue_total;


-- 4.4 Missing Delivery Timestamps

SELECT
    COUNT(*) AS delivered_orders_missing_delivery_time

FROM dbo.vw_orders

WHERE status = 'Delivered'
  AND delivered_at IS NULL;


-- 4.5 Missing Customer Ratings

SELECT
    COUNT(*) AS delivered_orders,

    COUNT(rating) AS rated_orders,

    COUNT(*) - COUNT(rating) AS missing_ratings

FROM dbo.vw_orders

WHERE status = 'Delivered';

GO





























