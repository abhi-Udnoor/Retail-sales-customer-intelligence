# CommerceScope
### Retail Sales & Customer Intelligence
**An End-to-End Data Analytics Project using Python, SQL Server and Power BI**

---

## 1. Project Overview

CommerceScope is an end-to-end data analytics portfolio project built around **FreshBox**, a fictional online grocery delivery business operating in Prague, Czech Republic.

The project simulates a real-world data analytics assignment: starting with synthetically generated business data, investigating its quality, preparing reliable analytical datasets, answering business questions, and presenting the findings through an interactive Power BI dashboard.

The objective is not simply to create charts. It is to demonstrate how a data analyst approaches a business problem, works with imperfect data, validates results, and translates analysis into meaningful business insights.

### Business questions

- How are revenue and order volumes changing over time?
- Which product categories and products contribute most to revenue?
- Which districts and delivery periods experience more delays?
- Is delivery performance associated with customer satisfaction?
- How many customers make another purchase within 60 days?
- Does the first delivery experience relate to customer retention?

---

## 2. Dataset: Intentionally Messy Synthetic Data

CommerceScope uses a **synthetically generated dataset** representing the fictional FreshBox online grocery delivery business.

The dataset was generated using Python. It does not contain real FreshBox customer information or actual commercial transactions.

The purpose was not simply to create realistic-looking records. We deliberately designed the dataset to contain **messy and imperfect data**, similar to the challenges a data analyst may encounter when working with real business systems.

### Why generate synthetic data?

- To create a realistic business scenario without exposing personal or confidential information.
- To practise working with multiple related business tables.
- To investigate missing values, inconsistent formats and incomplete records.
- To practise data profiling, cleaning and validation.
- To build a complete analytics project without depending on a company's private database.

### Intentionally introduced data-quality issues

The generated dataset includes controlled data-quality problems such as:

- Missing values in selected columns.
- Inconsistent date and time formats, including Czech-style and ISO-style representations.
- Incomplete delivery information.
- Missing customer ratings.
- Inconsistent data representations requiring investigation and standardisation.

These issues make data profiling and cleaning meaningful parts of the project.

**Important:** The dataset is entirely synthetic. The results represent the generated dataset only and should not be interpreted as actual company or market performance.

---

## 3. Dataset Structure

The project contains four original CSV datasets, imported into the raw layer of SQL Server.

| Dataset / Table | Rows | Columns | What one row represents |
|---|---:|---:|---|
| `customers` | 1,836 | 3 | One customer |
| `products` | 42 | 4 | One product |
| `orders` | 6,719 | 7 | One customer order |
| `order_items` | 26,558 | 4 | One product line within an order |
| **Total** | **35,155** | **18** | **Four related datasets** |

*Counts refer to the original source datasets used in the project.*

### Understanding the four tables

**1. Customers**

Contains customer-level information, including customer identifiers, district and registration information.

**2. Products**

Contains product-level information, including product identifiers, product names and category information.

**3. Orders**

Contains order-level information, including order identifiers, customer references, order dates, delivery information and order status.

**4. Order Items**

Contains individual product lines within orders, including order references, product references, quantities and item-level price information.

### How are the tables connected?

Consider a customer who places an order containing three different products.

- The Customers table identifies the customer.
- The Orders table records the order.
- The Order Items table records each purchased product separately.
- The Products table provides descriptive information about each product.

The relationships are:

- One customer can place multiple orders.
- One order can contain multiple order items.
- One product can appear in multiple order items.

Understanding what one row represents in each table is essential. Otherwise, joining tables and calculating totals can lead to duplicated records and incorrect business metrics.

---

## 4. Tools and Technologies

| Tool | Purpose | How it was used |
|---|---|---|
| Python | Data generation and analysis | Generates the synthetic dataset and supports exploratory analysis |
| Pandas | Data manipulation | Reads, investigates and transforms tabular data |
| NumPy | Numerical operations | Supports calculations and data generation |
| Jupyter Notebook | Interactive Python environment | Documents code, explanations and results together |
| SQL Server | Database management | Stores raw and cleaned datasets |
| SQL Server Management Studio (SSMS) | Database interface | Allows SQL queries to be written and executed |
| T-SQL | Data investigation and analysis | Profiles, cleans, transforms and analyses data |
| Power BI Desktop | Business intelligence | Builds the data model, measures and interactive report |
| DAX | Analytical calculations in Power BI | Creates measures and business KPIs |
| GitHub | Project documentation and version control | Stores project files and makes the work accessible |

---

## 5. Overall Project Workflow

The project follows this sequence:

**Business Understanding → Data Generation → Data Loading → Data Profiling → Data Cleaning → Data Modelling → SQL Analysis → Python Analysis → Power BI → Validation**

Each stage has a specific purpose. The next stage depends on the work completed in the previous one.

---

# 6. Step-by-Step Project Guide

This section explains how the project was carried out, why each stage was necessary, which tools were used, and where to go next when exploring the repository.

## Step 0 — Business Understanding and Requirements

**Business question: What problem are we trying to solve?**

Before writing code or analysing data, we defined the business scenario and the questions that the analysis should answer.

We identified the business objectives, scope, expected KPIs and analytical requirements.

**Tool:** Project documentation and Markdown.

**Deliverable:**

[CommerceScope Business Requirements Document](docs/CommerceScope_BRD.md)

**What to understand:** The requirements document explains why the data is needed and what decisions the analysis should support.

↓

## Step 1 — Synthetic Data Generation

**Question: Where will the data come from?**

Because FreshBox is a fictional business, we generated our own synthetic dataset using Python.

Four related CSV files were created:

- `customers.csv`
- `products.csv`
- `orders.csv`
- `order_items.csv`

The data includes deliberately introduced data-quality problems to make the profiling and cleaning stages resemble a realistic analytics assignment.

**Tools:** Python, Pandas, NumPy and Jupyter Notebook.

**Explore:** [01 — Generate Synthetic Data](python/01_generate_data.py)

**Data output:** The generated CSV files are used as the source data for the next stage.

**Why this matters:** We need a dataset that represents the business scenario before we can investigate its quality or answer business questions.

↓

## Step 2 — Load Data into SQL Server

**Question: How can we store and work with the generated data efficiently?**

The four CSV files were imported into Microsoft SQL Server.

We organised the database into separate layers:

- **Raw layer:** Original imported source data, retained without overwriting it.
- **Clean layer:** Prepared data with appropriate data types and cleaning rules.
- **Analytical layer:** SQL views designed to answer business questions.

**Tools:** SQL Server and SQL Server Management Studio (SSMS).

**SQL script:**

[01 — Load Raw Data](sql/01_load_raw.sql)

**Why this matters:** SQL Server provides a structured environment for joining related tables, investigating data quality and performing repeatable analysis.

↓

## Step 3 — Data Profiling

**Question: Can we trust the data before analysing it?**

Data profiling means systematically examining a dataset to understand its structure, completeness, validity and consistency.

We investigated:

- Number of rows and columns.
- Column names and data types.
- Missing and NULL values.
- Duplicate records and duplicate keys.
- Primary-key and foreign-key relationships.
- Date and numerical formats.
- Invalid values and inconsistent records.
- Relationships and consistency between tables.

**Tool:** SQL Server / T-SQL.

**SQL script:**

[02 — Data Profiling](sql/02_profile.sql)

**Why this matters:** A dataset may look correct at first glance but still contain missing values, invalid dates, duplicate records or broken relationships. These issues can produce misleading business results.

↓

## Step 4 — Data Cleaning and Preparation

**Question: What needs to be corrected or standardised before analysis?**

After profiling, we prepared the data in the clean layer while preserving the original raw data.

The preparation work included:

- Converting columns into appropriate data types.
- Standardising date and time representations.
- Investigating missing values.
- Checking duplicate records and key integrity.
- Validating relationships between tables.
- Checking numerical and categorical values for validity.
- Preserving meaningful missing information rather than automatically replacing everything with a default value.

### Important data treatment decisions

- Missing delivery timestamps must not automatically be classified as on-time or late.
- Missing customer ratings must not be treated as zero ratings.
- Missing district information should remain identifiable as unknown rather than being assigned an invented district.
- Data-quality problems should be investigated and handled according to their business meaning.

**Tool:** SQL Server / T-SQL.

**SQL script:**

[03 — Data Cleaning](sql/03_clean.sql)

**Why this matters:** Analysis should be performed on data whose structure, types and quality have been investigated.

↓

## Step 5 — Create Analytical Views

**Question: How can we prepare the cleaned data for business analysis?**

Instead of repeatedly writing complicated joins for every business question, we created reusable SQL views.

A SQL view is a saved query that presents data in a convenient structure without creating another independent copy of the underlying records.

The project includes three important analytical views:

| View | What one row represents | Main purpose |
|---|---|---|
| `dbo.vw_orders` | One order | Delivery, order and customer-level analysis |
| `dbo.vw_sales` | One delivered order item | Product, category, quantity and revenue analysis |
| `dbo.vw_first_order` | One eligible customer | First delivery performance and 60-day repeat-purchase analysis |

**Tool:** SQL Server / T-SQL.

**SQL script:**

[04 — Create Analytical Views](sql/04_create_views.sql)

**Why this matters:** Each view has a defined level of detail, also called its *grain*. Knowing the grain helps prevent incorrect aggregations and double counting.

↓

## Step 6 — SQL Business Analysis

**Question: What can the data tell us about the business?**

We used SQL to answer five business questions.

| Analysis | Business question |
|---|---|
| Q1 — Sales performance | How do monthly delivered orders and revenue change over time? |
| Q2 — Delivery performance | How does late delivery vary by district and time slot? |
| Q3 — Customer satisfaction | How do customer ratings differ between late and on-time deliveries? |
| Q4 — Customer retention | How does first delivery performance relate to 60-day repeat purchasing? |
| Q5 — Product performance | Which three products generate the highest revenue within each category? |

The analysis uses SQL concepts such as:

- `JOIN` to combine related datasets.
- `GROUP BY` and aggregate functions to calculate business metrics.
- `CASE` expressions to classify records.
- Common Table Expressions (CTEs) to organise complex queries.
- Window functions to rank products and identify first orders.
- Date functions to calculate monthly performance and observation periods.

**Tool:** SQL Server / T-SQL.

**SQL script:**

[05 — Business Analysis](sql/05_analysis.sql)

**Why this matters:** SQL transforms prepared data into answers to specific business questions.

↓

## Step 7 — Python Exploratory Analysis

**Question: Can we investigate the data and examine the analytical results using Python?**

Python was used for exploratory analysis and additional investigation.

The work focuses on understanding distributions, patterns and relationships in the data, and comparing relevant results with SQL.

**Tools:** Python, Pandas, NumPy, Matplotlib and Jupyter Notebook.

**Explore:** [02 — Python Exploratory Analysis](python/02_analysis.ipynb)

**Why this matters:** Python provides a flexible environment for exploratory analysis and visual investigation, complementing SQL-based analysis.

↓

## Step 8 — Power BI Data Modelling and Dashboard

**Question: How can we communicate the findings to business users?**

We used Power BI Desktop to build an interactive report.

The report contains five pages:

1. **Home:** Project landing page and navigation.
2. **Sales Analytics:** Revenue, delivered orders, average order value and product-category performance.
3. **Delivery Analytics:** Delivery rates, delays, customer ratings and district/time-slot comparisons.
4. **Customer Analytics:** Eligible customers, returning customers and repeat-purchase performance.
5. **Product Analytics:** Product revenue, units sold and product contribution.

### Understanding the Power BI Data Model

A data model defines how different tables are connected and how information flows between them. These relationships allow Power BI to filter data correctly and calculate meaningful business metrics.

#### 1. Source Tables and Relationships

The project uses four source tables, connected through the following one-to-many relationships:

- **Customers → Orders (1:*)**: One customer can place multiple orders, but each order belongs to one customer.
- **Orders → Order Items (1:*)**: One order can contain multiple product line items, but each order item belongs to one order.
- **Products → Order Items (1:*)**: One product can appear in multiple order items, but each order item refers to one product.

All three relationships use **single-direction cross-filtering**, meaning filters flow from the one-side table to the many-side table.

#### 2. Visualising the Data Model

The following image shows the actual relationships configured between the four source tables in Power BI Desktop.

![CommerceScope Power BI Data Model](screenshots/data%20model.png)

#### 3. What Is a Star Schema?

A star schema is a common data-modelling design used in analytical databases and business intelligence tools such as Power BI.

It generally consists of:

- **Fact tables:** Store measurable business events, such as orders, sales, quantities and revenue.
- **Dimension tables:** Store descriptive information used to analyse those events, such as customers, products, dates and locations.

In a typical star schema, a central fact table connects directly to multiple dimension tables, creating a star-like structure.

**How does this differ from the project model?**

The four-table structure implemented in this project is a relational chain, not a fully implemented star schema. Although it supports the required reporting and analysis, a separate star-schema design could be developed for a more dimensional analytical model.

**Tools:** Power BI Desktop and DAX.

**Power BI report:**

[CommerceScope Power BI Report](powerbi/CommerceScope.pbix)

**Screenshots:**

[Explore dashboard screenshots](screenshots/)

**Why this matters:** A well-designed model helps Power BI filter and aggregate information correctly and makes business reporting easier to maintain.

↓

## Step 9 — Final Validation

**Question: Are the dashboard numbers consistent with the underlying data?**

A dashboard can look professional and still contain incorrect calculations. Therefore, we compared important Power BI metrics against SQL results.

The validation included:

- Total revenue and delivered orders.
- Average order value.
- Monthly revenue and order counts.
- Revenue by category.
- Delivery counts and delivery rates.
- Average delivery delay.
- Customer ratings by delivery performance.
- Late delivery rates by district and time slot.
- Customer eligibility and repeat-purchase metrics.
- Product rankings and sales metrics.
- Duplicate key checks and revenue reconciliation.

We also investigated discrepancies instead of assuming that matching-looking results were correct.

**Tools:** SQL Server / T-SQL and Power BI.

**SQL script:**

[06 — Validation Checks](sql/06_validation_checks.sql)

**Why this matters:** Validation increases confidence that the business conclusions are supported by the underlying data.

---

## 7. Data Cleaning Principles

The project follows several important data-quality principles:

| Principle | How it is applied |
|---|---|
| Preserve raw data | Original source data is retained separately |
| Correct data types | Dates, numbers and identifiers are checked and converted appropriately |
| Investigate missing values | Missing data is examined in its business context |
| Check duplicates | Key fields and record duplication are investigated |
| Validate relationships | References between customers, orders, products and order items are checked |
| Preserve unknowns | Missing information is not automatically replaced with invented values |
| Validate calculations | Important analytical outputs are compared with SQL results |

The objective is not to make every missing value disappear. It is to make the data reliable and document how incomplete or invalid records affect the analysis.

---

## 8. Key Business Findings

### Sales Performance

- Total revenue: **4,300,562.80**
- Delivered orders: **6,364**
- Average order value: **675.76**
- October revenue declined by **15.2%** compared with the previous month.
- Household was the highest-revenue product category.

### Delivery Performance

- On-time delivery rate: **80.29%**
- Late delivery rate: **19.71%**
- Average delivery delay: **40.23 minutes**
- Evening late-delivery rate: **29.27%**, compared with **12.08%** during daytime.
- Average rating for late orders: **2.79/5**, compared with **4.25/5** for on-time orders.

### Customer Retention

- Eligible customers: **1,538**
- Returning customers: **1,120**
- 60-day repeat-purchase rate: **72.8%**
- Repeat-purchase rate after an on-time first delivery: **77.0%**
- Repeat-purchase rate after a late first delivery: **56.3%**

### Product Performance

- Active products: **42**
- Total units sold: **42,005**
- Top 10 products contributed approximately **49.0%** of total revenue.

These are results from the synthetic dataset. Observed associations do not prove that one factor caused another.

---

## 9. Business Recommendations

Based on the findings, FreshBox could investigate the following actions:

1. **Improve evening delivery operations:** Investigate delivery capacity, staffing and route planning during evening periods.
2. **Investigate high-delay districts:** Examine operational reasons behind differences in delivery performance across districts.
3. **Improve the first delivery experience:** Prioritise reliability for new customers, given the observed repeat-purchase difference.
4. **Monitor customer satisfaction:** Investigate the lower ratings associated with late deliveries.
5. **Monitor high-revenue products:** Track availability and performance of products that contribute substantially to revenue.

These recommendations are directions for further business investigation, not proven causal interventions.

---

## 10. How to Run the Project

This section explains how someone can reproduce the project.

### Requirements

- Python
- Jupyter Notebook
- Required Python packages from `requirements.txt`
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Power BI Desktop

### Reproduction sequence

**1. Obtain the project**

Clone or download the GitHub repository.

**2. Install Python dependencies**

Install the packages listed in `requirements.txt`.

**3. Generate the synthetic data**

Open the data-generation notebook in the `python/` folder and execute its cells to generate the four CSV files.

**4. Prepare the SQL Server database**

Create or connect to the required SQL Server database.

**5. Load the raw data**

Follow the instructions in:

[01 — Load Raw Data](sql/01_load_raw_data.sql)

Make sure the SQL script's file paths point to the location of your generated CSV files.

**6. Profile and clean the data**

Run the scripts in order:

- [02 — Data Profiling](sql/02_data_profiling.sql)
- [03 — Data Cleaning](sql/03_clean_data.sql)

**7. Create analytical views**

Run:

[04 — Create Analytical Views](sql/04_create_views.sql)

**8. Perform business analysis**

Run:

[05 — Business Analysis](sql/05_analysis.sql)

**9. Explore the Python analysis**

Open the relevant analysis notebook in the `python/` folder.

**10. Open the Power BI report**

Open `CommerceScope.pbix` using Power BI Desktop. Configure the data source connection to your SQL Server environment if required, then refresh the report.

**11. Validate the results**

Run:

[06 — Validation Checks](sql/06_validation_checks.sql)

Compare the SQL results with the Power BI report.

**Important:** The SQL scripts assume the expected database, schemas, source files and table names. Reproduction may require adapting local file paths and SQL Server connection settings.

---

## 11. Project Limitations

- The dataset is synthetic and does not represent actual business transactions.
- The analysis covers only the generated observation period.
- The 60-day repeat-purchase analysis includes customers with a complete observation window.
- Some delivered orders have missing delivery timestamps and cannot be classified as late or on time.
- Some customer ratings are missing.
- Observed relationships do not establish causation.
- Independent Python validation of all final dashboard metrics remains a future improvement.

---

## 12. Repository Structure

| Location | Purpose |
|---|---|
| `docs/` | Business requirements and project documentation |
| `sql/` | SQL loading, profiling, cleaning, views, analysis and validation |
| `python/` | Python data generation and analysis notebooks |
| `powerbi/` | Power BI report |
| `data/` | Dataset-related files, where included |
| `screenshots/` | Dashboard and data-model screenshots |
| `requirements.txt` | Python package requirements |
| `.gitignore` | Files excluded from Git tracking |

### Important Project Files

**Business Requirements**

[CommerceScope Business Requirements Document](docs/CommerceScope_BRD.md)

**SQL Scripts**

- [01 — Load Raw Data](sql/01_load_raw_data.sql)
- [02 — Data Profiling](sql/02_data_profiling.sql)
- [03 — Data Cleaning](sql/03_clean_data.sql)
- [04 — Create Analytical Views](sql/04_create_views.sql)
- [05 — Business Analysis](sql/05_analysis.sql)
- [06 — Validation Checks](sql/06_validation_checks.sql)

**Python**

[Explore the Python project folder](python/)

**Power BI**

[CommerceScope Power BI Report](powerbi/CommerceScope.pbix)

**Screenshots**

[Explore dashboard and model screenshots](screenshots/)

---

## 13. Final Note

CommerceScope demonstrates a complete analytical workflow: understanding a business problem, generating and investigating data, preparing reliable datasets, performing analysis, building an interactive dashboard, and validating the results.

The project is designed to demonstrate not only familiarity with analytical tools, but also the reasoning and data-quality practices behind sound business analysis.

**Project:** CommerceScope  
**Repository:** Retail-sales-customer-intelligence  
**Business scenario:** FreshBox — Synthetic Online Grocery Retailer  
**Location:** Prague, Czech Republic
