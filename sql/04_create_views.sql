
/*
===============================================================================
VIEW 1: dbo.vw_orders
===============================================================================

PURPOSE:
    Create an order-level analytical dataset by combining order,
    customer and order-item information.

GRAIN:
    One row per order.

SOURCE TABLES:
    clean.orders
    clean.customers
    clean.order_items

WHY THIS VIEW IS NEEDED:
    The project investigates whether late deliveries are a problem,
    where they occur and whether they are associated with lower ratings.

    To answer these questions, we need one consistent record per order
    containing its delivery performance, customer district, order date,
    time slot, rating and order value.

HOW IT WORKS:
    1. The totals CTE calculates the value of each order by summing
       quantity multiplied by unit price across its order items.

    2. The main query joins orders with customers to retrieve the
       customer's district.

    3. The order total is joined to the order using order_id.

    4. CAST extracts the calendar date from ordered_at.

    5. DATEPART extracts the order hour to classify orders into
       Day or Evening (17+).

    6. is_late identifies whether a delivered order arrived after
       its promised delivery timestamp.

BUSINESS RULES:
    - Only Delivered orders can be classified as late or on time.
    - Cancelled orders receive NULL for is_late.
    - Missing or unreliable delivery timestamps receive NULL.
    - Missing promised timestamps receive NULL for is_late.
    - A delivery after the promised timestamp is classified as late.
    - order_value represents the value of recorded order items,
      including items belonging to cancelled orders.
    - Missing order totals are displayed as zero.

IMPORTANT:
    is_late = 1  -> Late delivery.
    is_late = 0  -> On-time delivery.
    is_late = NULL -> Delivery performance cannot be evaluated.

BUSINESS QUESTIONS SUPPORTED:
    Q1: How do orders and revenue change each month?
    Q2: Where and when are deliveries late?
    Q3: Are late deliveries associated with lower ratings?

===============================================================================
*/

USE FreshBoxDB;
GO

CREATE OR ALTER VIEW dbo.vw_orders AS

WITH totals AS
(
    SELECT
        order_id,
        SUM(quantity * unit_price) AS order_value
    FROM clean.order_items
    GROUP BY order_id
)

SELECT
    o.order_id,
    o.customer_id,
    c.district,

    CAST(o.ordered_at AS DATE) AS order_date,

    o.ordered_at,
    o.promised_at,
    o.delivered_at,

    CASE
        WHEN DATEPART(HOUR, o.ordered_at) >= 17
            THEN 'Evening (17+)'
        ELSE 'Day'
    END AS time_slot,

    o.status,
    o.rating,

    COALESCE(t.order_value, 0) AS order_value,

    CASE
        WHEN o.status <> 'Delivered'
          OR o.delivered_at IS NULL
          OR o.promised_at IS NULL
            THEN NULL

        WHEN o.delivered_at > o.promised_at
            THEN 1

        ELSE 0
    END AS is_late

FROM clean.orders AS o

LEFT JOIN clean.customers AS c
    ON c.customer_id = o.customer_id

LEFT JOIN totals AS t
    ON t.order_id = o.order_id;
GO


/*
===============================================================================
VIEW 2: dbo.vw_sales
===============================================================================

PURPOSE:
    Create a product-level sales dataset containing delivered order items,
    product names, product categories, quantities and revenue.

GRAIN:
    One row per product line belonging to a delivered order.

SOURCE TABLES:
    clean.order_items
    clean.orders
    clean.products

WHY THIS VIEW IS NEEDED:
    The project needs to investigate delivered sales revenue and identify
    the highest-revenue products within each product category.

    The order-item table contains quantities and unit prices, while the
    products table contains product names and categories.

    This view combines these details into one reusable analytical dataset.

HOW IT WORKS:
    1. Starts with cleaned order-item records.

    2. Joins the order table and retains only orders with Delivered status.

    3. Joins the product table to retrieve product names and categories.

    4. Calculates product-line revenue by multiplying quantity
       by the actual unit price recorded for that order item.

WHY INNER JOIN IS USED:
    Only order items with matching orders and products are required.
    Profiling confirmed that the raw dataset contains no orphan
    relationships.

BUSINESS RULES:
    - Only Delivered orders are included.
    - Cancelled orders are excluded.
    - Negative-quantity records are excluded because they are retained
      separately in clean.order_items_exceptions.
    - Actual order-item prices are used instead of product list prices.
    - Revenue is calculated at product-line level.

IMPORTANT:
    revenue = quantity * unit_price.

    This view provides delivered sales revenue, not the total value
    of all placed orders.

BUSINESS QUESTIONS SUPPORTED:
    Q1: How do orders and revenue change each month?
    Q5: Which three products earn the most in each category?

===============================================================================
*/

CREATE OR ALTER VIEW dbo.vw_sales AS

SELECT
    i.order_id,
    p.category,
    p.product_name,
    i.quantity,

    i.quantity * i.unit_price AS revenue

FROM clean.order_items AS i

INNER JOIN clean.orders AS o
    ON o.order_id = i.order_id
   AND o.status = 'Delivered'

INNER JOIN clean.products AS p
    ON p.product_id = i.product_id;
GO


/*
===============================================================================
VIEW 3: dbo.vw_first_order
===============================================================================

PURPOSE:
    Create a customer-level dataset to investigate whether a late
    first delivery is associated with a lower likelihood of repeat purchasing.

GRAIN:
    One row per eligible customer.

SOURCE:
    dbo.vw_orders

WHY THIS VIEW IS NEEDED:
    The project investigates whether customers who experience a late
    first delivery are less likely to place another order.

    To answer this, we need to identify each customer's first delivered
    order, determine whether it was late, and check whether another order
    was placed within the following 60 days.

HOW IT WORKS:

    1. RANKED CTE:
       - Considers Delivered orders.
       - Partitions records by customer_id.
       - Uses ROW_NUMBER() to rank orders chronologically.
       - Assigns order_no = 1 to the first delivered order.

    2. MAIN QUERY:
       - Keeps only the first delivered order for each customer.
       - Retrieves the customer's district and first delivery performance.
       - Uses EXISTS to check whether the customer placed another order
         within 60 days after receiving the first delivery.

    3. OBSERVATION WINDOW:
       - Customers are included only when their first delivery occurred
         at least 60 days before the latest order timestamp in the dataset.
       - This avoids incorrectly classifying customers as non-returning
         when they have not yet had a full 60-day observation period.

BUSINESS RULES:
    - First order means first DELIVERED order, not first order placed.
    - The repeat-purchase period starts after the first delivery.
    - Any subsequent order counts, including one later cancelled.
    - The first delivery must have a valid lateness classification.
    - Customers without a complete 60-day observation window are excluded.

WHY ROW_NUMBER() IS USED:
    A customer may have multiple delivered orders.
    ROW_NUMBER() ranks these orders so that we can select only
    the earliest delivered order.

WHY EXISTS IS USED:
    We only need to determine whether a subsequent order exists.
    EXISTS checks for at least one qualifying record without
    multiplying customer records through a join.

IMPORTANT:
    came_back = 1 -> At least one subsequent order was placed.
    came_back = 0 -> No subsequent order was placed within 60 days.

    This view measures repeat purchasing, not successful repeat delivery.

    The results indicate an association between first-delivery experience
    and repeat purchasing. They do not prove that delivery delays caused
    customers to stop purchasing.

BUSINESS QUESTION SUPPORTED:
    Q4: Do customers return less after a late first delivery?

===============================================================================
*/

CREATE OR ALTER VIEW dbo.vw_first_order AS

WITH ranked AS
(
    SELECT *,
        ROW_NUMBER() OVER
        (
            PARTITION BY customer_id
            ORDER BY ordered_at, order_id
        ) AS order_no
    FROM dbo.vw_orders
    WHERE status = 'Delivered'
)
SELECT
    f.customer_id,
    f.district,
    f.order_date AS first_order_date,
    f.delivered_at AS first_delivery_at,
    f.is_late AS first_order_late,
    CASE
        WHEN EXISTS
        (
            SELECT 1
            FROM dbo.vw_orders AS r
            WHERE r.customer_id = f.customer_id
              AND r.ordered_at > f.delivered_at
              AND r.ordered_at <=
                  DATEADD(DAY, 60, f.delivered_at)
        )
        THEN 1
        ELSE 0
    END AS came_back
FROM ranked AS f
WHERE f.order_no = 1
  AND f.is_late IS NOT NULL
  AND f.delivered_at IS NOT NULL
  AND f.delivered_at <=
  (
      SELECT DATEADD(DAY, -60, MAX(ordered_at))
      FROM dbo.vw_orders
  );
GO


-------------------------------------------------------------------------------
-------------------------------------------------------------------------------
-- Check 1 — Do the views exist and return records? --

SELECT 'vw_orders' AS view_name, COUNT(*) AS total_records
FROM dbo.vw_orders

UNION ALL

SELECT 'vw_sales', COUNT(*)
FROM dbo.vw_sales

UNION ALL

SELECT 'vw_first_order', COUNT(*)
FROM dbo.vw_first_order;

-- Check 2 — Does vw_orders have one row per order?

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS distinct_orders
FROM dbo.vw_orders;

-- Check 3 — Does vw_first_order have one row per customer?

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT customer_id) AS distinct_customers
FROM dbo.vw_first_order;

-- Check 4 — Review the delivery classifications.

SELECT
    status,
    is_late,
    COUNT(*) AS total_orders
FROM dbo.vw_orders
GROUP BY status, is_late
ORDER BY status, is_late;