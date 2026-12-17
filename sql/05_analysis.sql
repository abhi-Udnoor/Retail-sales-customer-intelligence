
/*
================================================================================
DATABASE:      FreshBoxDB
SCRIPT:        05_analysis.sql
PURPOSE:       Business Analysis

OVERVIEW:
This script uses the cleaned analytical views to answer five key business
questions about sales performance, delivery reliability, customer satisfaction,
repeat purchasing behaviour, and product performance.

BUSINESS QUESTIONS:
Q1. How are orders and revenue changing each month?
Q2. Where and when are deliveries most frequently late?
Q3. Is there an association between delivery delays and customer ratings?
Q4. Do customers return less often when their first delivery is late?
Q5. Which three products generate the highest revenue in each category?

DATA SOURCES:
- dbo.vw_orders
- dbo.vw_sales
- dbo.vw_first_order

IMPORTANT NOTES:
- Revenue is calculated using actual order-item selling prices.
- Sales analysis includes delivered orders only.
- Missing ratings are excluded from average rating calculations.
- Repeat purchasing is measured within 60 days after the first delivery.
- Associations do not establish causation.
================================================================================
*/

USE FreshBoxDB;
GO


/*==============================================================================
Q1. MONTHLY ORDER AND REVENUE PERFORMANCE

BUSINESS QUESTION:
How are the number of delivered orders and revenue changing each month?

WHY THIS ANALYSIS MATTERS:
Monthly trends help us understand business performance over time.
Comparing each month with the previous month highlights growth or decline.

METRICS:
- Delivered orders: Number of delivered orders in each month.
- Revenue: Total value of delivered orders.
- Orders growth (%): Month-over-month percentage change in order count.
- Revenue growth (%): Month-over-month percentage change in revenue.

SQL CONCEPTS:
- CTE: Organizes monthly aggregated results.
- DATEFROMPARTS: Creates a consistent first-day-of-month date.
- LAG: Retrieves the previous month's value.
- NULLIF: Prevents division by zero.
==============================================================================*/

WITH monthly AS
(
    SELECT
        DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS order_month,
        COUNT(*) AS delivered_orders,
        SUM(order_value) AS revenue
    FROM dbo.vw_orders
    WHERE status = 'Delivered'
    GROUP BY
        DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)
),

monthly_comparison AS
(
    SELECT
        order_month,
        delivered_orders,
        revenue,

        LAG(delivered_orders) OVER
            (ORDER BY order_month) AS previous_month_orders,

        LAG(revenue) OVER
            (ORDER BY order_month) AS previous_month_revenue

    FROM monthly
)

SELECT
    order_month,
    delivered_orders,
    revenue,

    CAST(
        100.0 * (delivered_orders - previous_month_orders)
        / NULLIF(previous_month_orders, 0)
        AS DECIMAL(6,1)
    ) AS orders_growth_pct,

    CAST(
        100.0 * (revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0)
        AS DECIMAL(6,1)
    ) AS revenue_growth_pct

FROM monthly_comparison
ORDER BY order_month;
GO


/*==============================================================================
Q2. DELIVERY RELIABILITY BY DISTRICT AND TIME OF DAY

BUSINESS QUESTION:
Where and when are deliveries most frequently late?

WHY THIS ANALYSIS MATTERS:
Identifying districts and time periods with higher late-delivery rates
helps the business locate operational problem areas and prioritize
further investigation.

METRICS:
- Orders: Number of delivered orders with a valid delivery assessment.
- Late percentage: Percentage of those orders delivered after the promise.

SQL CONCEPTS:
- AVG of a binary 0/1 column calculates the proportion of positive outcomes.
- GROUP BY compares different district and time-slot combinations.
- HAVING excludes groups with fewer than 30 observations.

NOTE:
Orders with unknown district information are retained in a separate
NULL group rather than silently discarded.
==============================================================================*/

SELECT
    district,
    time_slot,
    COUNT(*) AS assessed_orders,

    CAST(
        100.0 * AVG(1.0 * is_late)
        AS DECIMAL(5,1)
    ) AS late_pct

FROM dbo.vw_orders

WHERE is_late IS NOT NULL

GROUP BY
    district,
    time_slot

HAVING COUNT(*) >= 30

ORDER BY
    late_pct DESC;
GO


/*==============================================================================
Q3. DELIVERY DELAYS AND CUSTOMER SATISFACTION

BUSINESS QUESTION:
Is there an association between late deliveries and customer ratings?

WHY THIS ANALYSIS MATTERS:
Customer ratings provide an indication of customer satisfaction.
Comparing ratings between late and on-time deliveries helps assess
whether delivery reliability is associated with customer experience.

METRICS:
- Rated orders: Number of orders with a submitted rating.
- Average rating: Mean customer rating for each delivery group.

SQL CONCEPTS:
- CASE: Converts the binary delivery flag into readable categories.
- COUNT(rating): Counts only non-NULL ratings.
- AVG(rating): Calculates the average while ignoring NULL values.

NOTE:
Only orders with valid delivery assessments are included.
Missing ratings are excluded from the average.

A difference in average ratings indicates an association,
not proof that late deliveries cause lower satisfaction.
==============================================================================*/

SELECT
    CASE
        WHEN is_late = 1 THEN 'Late'
        WHEN is_late = 0 THEN 'On time'
    END AS delivery_performance,

    COUNT(rating) AS rated_orders,

    CAST(
        AVG(1.0 * rating)
        AS DECIMAL(4,2)
    ) AS avg_rating

FROM dbo.vw_orders

WHERE is_late IS NOT NULL

GROUP BY is_late

ORDER BY is_late DESC;
GO


/*==============================================================================
Q4. FIRST-DELIVERY PERFORMANCE AND CUSTOMER RETENTION

BUSINESS QUESTION:
Do customers return less often when their first delivery is late?

WHY THIS ANALYSIS MATTERS:
Customer retention is important for long-term business performance.
This analysis examines whether the delivery experience associated
with a customer's first delivered order is related to subsequent
purchasing behaviour.

METRICS:
- Customers: Number of eligible customers in each first-delivery group.
- Came back: Whether the customer placed another order within 60 days.
- Came back percentage: Percentage of customers who placed another order.

OBSERVATION WINDOW:
Only customers whose first delivery occurred at least 60 days before
the end of the available order data are included.

IMPORTANT DEFINITION:
A repeat purchase means another order was placed within 60 days after
the first delivery. The subsequent order does not have to be delivered.

NOTE:
This is an observational comparison. It does not establish that
a late first delivery causes a customer not to return.
==============================================================================*/

SELECT
    CASE
        WHEN first_order_late = 1 THEN 'Late'
        WHEN first_order_late = 0 THEN 'On time'
    END AS first_delivery_performance,

    COUNT(*) AS eligible_customers,

    SUM(came_back) AS returning_customers,

    CAST(
        100.0 * AVG(1.0 * came_back)
        AS DECIMAL(5,1)
    ) AS came_back_pct

FROM dbo.vw_first_order

GROUP BY first_order_late

ORDER BY first_order_late DESC;
GO


/*==============================================================================
Q5. TOP THREE REVENUE-GENERATING PRODUCTS IN EACH CATEGORY

BUSINESS QUESTION:
Which three products generate the highest revenue in each category?

WHY THIS ANALYSIS MATTERS:
Product-level revenue analysis identifies the strongest revenue
contributors within each category. This can support product assortment,
inventory planning, and commercial decision-making.

METRICS:
- Revenue: Total revenue generated by each product.
- Position: Product's revenue ranking within its category.

SQL CONCEPTS:
- CTE: Separates aggregation from ranking.
- SUM: Calculates total revenue per product.
- RANK: Ranks products within each category.
- PARTITION BY: Restarts ranking separately for each category.

NOTE:
Only delivered sales are included.
RANK is used instead of ROW_NUMBER so that products with tied revenue
receive the same ranking. Consequently, a category may return more
than three products if there are ties within the top three positions.
==============================================================================*/

WITH product_sales AS
(
    SELECT
        category,
        product_name,
        SUM(revenue) AS total_revenue

    FROM dbo.vw_sales

    GROUP BY
        category,
        product_name
),

ranked_products AS
(
    SELECT
        category,
        product_name,
        total_revenue,

        RANK() OVER
        (
            PARTITION BY category
            ORDER BY total_revenue DESC
        ) AS revenue_position

    FROM product_sales
)

SELECT
    category,
    revenue_position,
    product_name,
    total_revenue

FROM ranked_products

WHERE revenue_position <= 3

ORDER BY
    category,
    revenue_position,
    product_name;
GO


/*==============================================================================
END OF BUSINESS ANALYSIS

The five queries provide an analytical overview of:
1. Monthly business performance.
2. Delivery reliability across districts and time periods.
3. The relationship between delivery delays and customer ratings.
4. The relationship between first-delivery performance and repeat purchasing.
5. Product-level revenue contribution.

These findings will form the basis of the CommerceScope business insights
and final recommendations.
==============================================================================*/
