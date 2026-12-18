# CommerceScope: Project Brief

| | |
|---|---|
| **Business** | FreshBox, a fictional online grocery delivery company in Prague |
| **Business owner** | Operations Manager (fictional role) |
| **Version** | 1.0|
| **Project type** | Self-initiated data analytics portfolio project |
| **Data** | Synthetic, generated specifically for this project |

## Problem

FreshBox operates across ten Prague districts. Management needs a clearer understanding of sales performance, delivery delays, customer satisfaction and repeat purchasing behaviour. In particular, it needs to identify where and when late deliveries are more common and understand how delivery performance relates to customer ratings and repeat purchases.

## Goal

Develop a validated, five-page Power BI report that answers five business questions and helps management identify areas for further operational investigation and improvement.

## Requirements

| ID | Business question | Key metrics | Dashboard page | Completion criteria |
|---|---|---|---|---|
| **BR-01** | How do sales change over time? | Revenue, delivered orders, average order value (AOV), monthly revenue growth | Sales | Revenue reconciles with SQL results; monthly revenue and order trends are consistent with database results. |
| **BR-02** | Where and when are deliveries late? | Late delivery rate, average delay among late orders | Delivery | District and time-slot rates reconcile with SQL results. Group sizes are considered when interpreting percentages. |
| **BR-03** | Do late deliveries receive lower customer ratings? | Average rating for late and on-time deliveries; number of rated orders | Delivery | Missing ratings are excluded, not treated as zero; averages and rated-order counts reconcile with SQL results. |
| **BR-04** | Do customers return less often after a late first delivery? | Overall 60-day repeat purchase rate; repeat rate by first-delivery performance | Customer | Only customers with a complete 60-day observation window are included; eligible and returning customer counts reconcile with SQL results. |
| **BR-05** | Which products generate the highest revenue? | Top three products by revenue in each category; top-ten product revenue contribution | Product | Product rankings and revenue calculations reconcile with SQL results. |

The Power BI report contains five pages: **Home, Sales Analytics, Delivery Analytics, Customer Analytics and Product Analytics**.

## Agreed business rules

- **Late delivery:** An order is late when its actual delivery timestamp is later than its promised delivery timestamp. No grace period is applied.
- **Delivery classification:** Only delivered orders with valid actual and promised delivery timestamps are classified as late or on time. Orders without reliable timestamps remain unclassified.
- **Late delivery rate:** Calculated using assessable delivered orders as the denominator. In the final results, 1,242 of 6,301 assessable delivered orders were late (19.71%). Another 63 delivered orders could not be classified.
- **Revenue:** Revenue analysis includes delivered orders and excludes cancelled and other non-delivered orders.
- **Customer ratings:** Missing ratings are excluded from average-rating calculations.
- **Districts:** Missing district values are retained and displayed as "Unknown".
- **60-day repeat purchase:** A customer is considered returning if they place another order within 60 days after their first delivered order. Only customers with a complete 60-day observation window are eligible.
- **Product ranking:** Products are ranked by revenue within each product category.

## Scope

**In scope:**
- Synthetic data generation and data-quality profiling.
- Data cleaning, transformation and SQL analytical views.
- SQL business analysis and validation.
- Supplementary Python exploratory analysis.
- Five-page Power BI dashboard.
- Project documentation and reporting.

**Out of scope:**
- Live business data or production deployment.
- Forecasting and predictive churn modelling.
- Delivery capacity measurement or optimisation.
- Logistics costs, profitability and profit-margin analysis.
- Proving causal relationships between delivery performance and customer behaviour.

## Data overview

The project uses four synthetic source tables covering January to October 2026:

| Table | Rows | Description |
|---|---:|---|
| `customers` | 1,836 | Customer records |
| `products` | 42 | Product catalogue |
| `orders` | 6,719 | Customer orders |
| `order_items` | 26,558 | Products and quantities within orders |

The raw data deliberately contains imperfections, including duplicate records, missing values, inconsistent date formats, inconsistent district labels, irregular price formats and invalid values. These issues are investigated during profiling and addressed during data preparation.

## Risks and limitations

| Risk or limitation | How it is addressed |
|---|---|
| Poor data quality may affect results | Profile the raw data, document cleaning rules and validate analytical results against SQL. |
| Missing delivery timestamps may distort delivery rates | Keep unclassifiable orders separate and use only assessable delivered orders in the late-delivery-rate denominator. |
| Small groups may produce misleading percentages | Consider group sizes when interpreting delivery performance. |
| Correlation does not prove causation | Describe observed relationships without claiming that late delivery directly causes lower ratings or fewer repeat purchases. |
| No cost or profit information is available | Report revenue and operational metrics only; do not calculate profitability or delivery costs. |
| Synthetic data does not represent actual company performance | Treat all findings as results from a simulated business scenario, not real FreshBox operations. |
