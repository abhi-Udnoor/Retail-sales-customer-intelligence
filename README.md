# CommerceScope: Retail Sales & Customer Intelligence

**An end-to-end data analytics project using Python, SQL Server and Power BI**

![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927) ![Python](https://img.shields.io/badge/Python-pandas%20%7C%20matplotlib-3776AB) ![Power BI](https://img.shields.io/badge/Power%20BI-DAX-F2C811)

![Home dashboard](screenshots/01_home.png)

> **Data note:** FreshBox is a fictional online grocery retailer. All data was generated using Python for this portfolio project. The results describe this synthetic dataset only; they are not facts about a real company or the Prague market.

---

## 1. Project at a glance

**In plain words:** FreshBox is a fictional online supermarket in Prague. Management wants to understand sales performance, delivery delays, customer experience, repeat purchases and product performance.

I generated a deliberately imperfect dataset, investigated and cleaned it using SQL Server, created analytical views, answered five business questions and built an interactive five-page Power BI dashboard.

The goal was to demonstrate a complete data analytics workflow: starting with a business problem, preparing data that can be trusted, analysing it and communicating useful findings.

| | |
|---|---|
| **Business problem** | How are sales performing, where are deliveries late, how do customers respond, and which products generate the most revenue? |
| **Data** | 4 related synthetic tables, 35,155 raw rows and 18 columns |
| **Tools** | Python, SQL Server (T-SQL), Power BI (DAX), GitHub |
| **Result** | Data generation, profiling, cleaning, analytical views, 5 SQL business analyses, validation checks and a 5-page dashboard |
| **My role** | End-to-end project: business questions, data generation, data preparation, SQL analysis, dashboard development, validation and documentation |

### Key results in 30 seconds

- **4.30 million** in total revenue from **6,364 delivered orders**. Average order value: **675.76** (displayed in Power BI as Kč).
- **19.71%** of assessable delivered orders were late. Late deliveries were approximately **40.23 minutes** late on average.
- Evening orders had a **29.27%** late delivery rate, compared with **12.08%** for day orders.
- **Praha 4 (31.32%)** and **Praha 9 (30.25%)** had the highest late delivery rates among the displayed district groups.
- Average customer rating was **2.79 / 5** for late deliveries and **4.25 / 5** for on-time deliveries.
- The 60-day repeat-purchase rate was **56.3%** after a late first delivery and **77.0%** after an on-time first delivery.
- October revenue was **15.2% lower** than September revenue.
- The top 10 products contributed **49.0%** of total revenue.

**Delivery measurement note:** There were 6,364 delivered orders, but only 6,301 had usable delivery information for classifying performance. The remaining 63 could not reliably be classified as late or on time. Therefore, the 19.71% late rate uses 6,301 assessable delivered orders as its denominator.

### How to read this repository in 5 minutes

| Time | What to look at |
|---|---|
| 1 min | This overview and the dashboard screenshots in [`screenshots/`](screenshots/) |
| 3 min | [Business Requirements Document](docs/CommerceScope_BRD.md) |
| 5 min | The SQL workflow in [`sql/`](sql/), especially `03_clean.sql`, `04_create_views.sql` and `05_analysis.sql` |

---

## 2. Business questions

The analysis was organised around five core business questions.

| # | Business question | Where it is answered |
|---|---|---|
| Q1 | How do sales revenue and delivered orders change over time? | SQL Q1, Sales Analytics dashboard |
| Q2 | Which districts and time slots have the highest late delivery rates? | SQL Q2, Delivery Analytics dashboard |
| Q3 | How do customer ratings differ between late and on-time deliveries? | SQL Q3, Delivery Analytics dashboard |
| Q4 | Is the likelihood of a repeat purchase different after a late versus an on-time first delivery? | SQL Q4, Customer Analytics dashboard |
| Q5 | Which products generate the highest revenue within each product category? | SQL Q5, Product Analytics dashboard |

---

## 3. Findings and recommendations

### What we found

| Area | Finding | Evidence |
|---|---|---|
| Sales | Revenue increased through August and then declined. | Revenue was approximately 0.13M in January, 0.57M in July and August, and 0.46M in October. October was 15.2% below September. |
| Sales | Household, Meat and Drinks generated the largest category revenues. | Household: 1.37M; Meat: 1.05M; Drinks: 0.90M. |
| Delivery | Evening orders had a higher late delivery rate than day orders. | Evening: 29.27%; Day: 12.08%. |
| Delivery | Praha 4 and Praha 9 had the highest displayed district late delivery rates. | Praha 4: 31.32%; Praha 9: 30.25%. |
| Customer experience | Late deliveries were associated with lower average ratings. | Late: 2.79 / 5; On time: 4.25 / 5. |
| Repeat purchase | The late-first-delivery group had a lower 60-day repeat-purchase rate. | Late first delivery: 56.3%; On-time first delivery: 77.0%. |
| Products | The top 10 products generated a substantial share of revenue. | Top 10 products contributed 49.0% of total revenue. |
| Products | Product revenue varied even though units sold were in a relatively similar range. | Products sold roughly 925–1,070 units each; revenue differed across products. |

**How to interpret these findings:** These are patterns in the generated dataset. For example, lower repeat purchasing after a late first delivery does not prove that the delay caused a customer not to return. Similarly, differences in product revenue do not by themselves establish whether price, discounts or product mix caused the differences.

### Recommendations

| # | Suggested action | How to evaluate it |
|---|---|---|
| 1 | Investigate evening delivery capacity, particularly in Praha 4 and Praha 9. | Compare late delivery rates by district and time slot after any operational change. |
| 2 | Review delivery promises for time slots and districts with consistently higher late rates. | Monitor late delivery rates and customer ratings before and after a controlled change. |
| 3 | Investigate the customer experience following a late first delivery. | Track repeat-purchase behaviour and test any retention intervention against a comparison group. |
| 4 | Monitor customer ratings by delivery performance. | Review average ratings and rating distributions over time. |
| 5 | Review product margins before prioritising products for promotion. | Combine revenue with product cost and margin data, which are not available in this project. |

These are recommendations for further investigation and testing, not proven solutions. The project identifies associations and patterns; it does not establish causation or quantify financial savings.

---

## 4. How the project was done

```mermaid
flowchart TD
    A[Business questions and requirements]
    A --> B[Generate synthetic data with Python]
    B --> C[Load raw data into SQL Server]
    C --> D[Profile data quality]
    D --> E[Clean and standardise data]
    E --> F[Create analytical views]
    F --> G[SQL business analysis]
    G --> H[Power BI dashboard]
    G --> I[SQL validation checks]
    J[Supplementary Python exploration]
    H --> K[Findings and recommendations]
    I --> K
    J --> K
```

| Step | What | Tool | File |
|---|---|---|---|
| 0 | Define the business questions and scope | Markdown | [Business Requirements](docs/CommerceScope_BRD.md) |
| 1 | Generate the synthetic data | Python | [`python/01_generate_data.py`](python/01_generate_data.py) |
| 2 | Load the original data | SQL Server | [`sql/01_load_raw.sql`](sql/01_load_raw.sql) |
| 3 | Profile data quality | T-SQL | [`sql/02_profile.sql`](sql/02_profile.sql) |
| 4 | Clean and standardise the data | T-SQL | [`sql/03_clean.sql`](sql/03_clean.sql) |
| 5 | Create analytical views | T-SQL | [`sql/04_create_views.sql`](sql/04_create_views.sql) |
| 6 | Answer the five business questions | T-SQL | [`sql/05_analysis.sql`](sql/05_analysis.sql) |
| 7 | Perform supplementary exploratory analysis | Python | [`python/02_analysis.ipynb`](python/02_analysis.ipynb) |
| 8 | Build the interactive dashboard | Power BI, DAX | [`powerbi/CommerceScope.pbix`](powerbi/CommerceScope.pbix) |
| 9 | Validate key analytical results | T-SQL | [`sql/06_validation_checks.sql`](sql/06_validation_checks.sql) |

---

## 5. Step by step: what I did and why

### Step 0: Business understanding

- **What:** Defined the fictional business scenario, business problem, five analytical questions, measurement rules and project scope.
- **Why:** Without a clear business question, analysis can become a collection of unrelated charts. The questions determine which data, calculations and outputs are needed.
- **Result:** [CommerceScope Business Requirements Document](docs/CommerceScope_BRD.md).

### Step 1: Generate the data

- **What:** A Python script generates four related CSV files: `customers`, `products`, `orders` and `order_items`.
- **Why synthetic:** Real business data is often private. A synthetic dataset makes it possible to build a complete, reproducible portfolio project while deliberately introducing data-quality challenges.
- **Reproducibility:** A fixed random seed is used so the generated dataset can be reproduced by running the script.

**Data is intentionally imperfect:**

| Problem introduced | Example |
|---|---|
| Duplicate records | Repeated customer or order records |
| Inconsistent district labels | `Praha 4`, `praha 4`, `PRAHA 4`, `Prague 4`, `Praha4` |
| Mixed date formats | `2026-03-05 18:20` and `05.03.2026 18:20` |
| Prices stored as text | `49,90` and `49.90 Kč` |
| Invalid values | Negative quantities and delivery timestamps before the order timestamp |
| Missing values | Missing delivery timestamps, ratings and district information |

### Step 2: Load into SQL Server

- **What:** Loaded the source CSV files into a raw data layer in SQL Server.
- **Why:** The original source data should be preserved. Keeping it separate from cleaned data makes it possible to investigate issues and compare the original values with the prepared results.
- **Database:** `FreshBoxDB`.
- **Layers:**
  - `raw` — original source data.
  - `clean` — standardised and prepared data.
  - `dbo` — analytical views used for business analysis.

### Step 3: Profile the data

- **What:** Investigated row counts, duplicate records, missing values, inconsistent district labels, date and price formats, invalid values and key relationships.
- **Why:** Data can look reasonable at first glance while still containing issues that distort business calculations.
- **Main objective:** Understand the quality and structure of the data before deciding how to clean it.

### Step 4: Clean the data

- **What:** Created cleaned tables while preserving the original raw data.

| Problem | Cleaning approach |
|---|---|
| Duplicate records | Investigate duplicate keys and retain the appropriate record for the analytical grain. |
| District spelling variations | Standardise district labels to a consistent form such as `Praha N`. |
| Mixed date formats | Convert supported formats into a consistent date/time data type. |
| Price stored as text | Standardise decimal separators and remove currency text before numeric conversion. |
| Invalid quantities | Exclude invalid negative-quantity records from the analytical data. |
| Delivery before order | Treat the invalid delivery timestamp as untrusted rather than using it for delivery-performance classification. |
| Missing rating | Preserve as missing; do not treat it as a zero rating. |
| Missing delivery timestamp | Preserve as missing; do not classify the order as late or on time. |

**Principle:** Cleaning should improve data reliability without inventing information. Missing or untrusted values remain visible and are handled according to the analytical question.

### Step 5: Create analytical views

A **view** is a saved SQL query that presents data in a reusable structure. Each view has a defined **grain**, meaning what one row represents.

| View | One row represents | Used for |
|---|---|---|
| `dbo.vw_orders` | One order | Delivery, ratings and order-level analysis |
| `dbo.vw_sales` | One delivered order item | Revenue, products and category analysis |
| `dbo.vw_first_order` | One eligible customer | First delivery and 60-day repeat-purchase analysis |

Separating these analytical views helps prevent double counting when combining order-level and order-item-level data.

### Step 6: SQL analysis

Five SQL analyses answer the five business questions.

SQL techniques used include:

- `JOIN` to combine related tables.
- `GROUP BY` and aggregate functions to summarise data.
- `CASE` to classify records.
- Common Table Expressions (CTEs) to organise multi-step queries.
- Window functions such as `LAG`, `RANK` and `ROW_NUMBER`.
- Date functions to calculate monthly trends and observation windows.
- `HAVING` and filtering to control which groups appear in the analysis.

### Step 7: Python exploratory analysis

- **What:** Used a Jupyter notebook for supplementary exploratory data analysis and visual exploration.
- **Why:** Python provides another environment for examining distributions, patterns and relationships in data.
- **Important limitation:** The attempted Python connection to SQL Server encountered a connection timeout. Therefore, the Python notebook is presented as supplementary exploration, not as a completed independent validation of SQL views or Power BI measures.

### Step 8: Power BI dashboard

The final Power BI report contains five pages, each with a clear purpose.

| Page | Business question | Main content |
|---|---|---|
| Home | Where should the user start? | Project overview and navigation |
| Sales Analytics | How is sales performance changing? | Revenue, delivered orders, average order value, monthly trends and category revenue |
| Delivery Analytics | Where and when are deliveries late? | Late delivery rate, average delay, district and time-slot comparisons, customer ratings |
| Customer Analytics | Does first-delivery performance relate to repeat purchasing? | Eligible customers, returning customers and 60-day repeat-purchase rate |
| Product Analytics | Which products generate the most revenue? | Top products, units sold and revenue contribution |

![Sales Analytics](screenshots/02_sales_analytics.png)

![Delivery Analytics](screenshots/03_delivery_analytics.png)

![Customer Analytics](screenshots/04_customer_analytics.png)

![Product Analytics](screenshots/05_product_analytics.png)

**Power BI data model**

The report uses four tables connected through three one-to-many relationships:

- Customers → Orders.
- Orders → Order_Items.
- Products → Order_Items.

![Power BI data model](screenshots/data_model.png)

This is a relational model with single-direction filtering. It is not a star schema. A separate fact-and-dimension model could be explored as a future improvement.

### Step 9: Validate

- **What:** Used SQL validation queries to compare key analytical results with the Power BI report.
- **Why:** A dashboard can look professional and still contain incorrect calculations. Validation checks whether the reported numbers are supported by the underlying analytical data.
- **Validated areas:** Revenue, delivered orders, average order value, monthly revenue, delivery classifications, delay, ratings, repeat-purchase results and product analysis.
- **Files:** [`sql/06_validation_checks.sql`](sql/06_validation_checks.sql).

The key SQL validation results reconciled with the Power BI report. The Python-to-SQL cross-validation remains incomplete and is not claimed as a completed validation step.

---

## 6. The data

The project uses four original CSV files generated by the Python script.

| Table | Raw rows | Columns | Expected grain |
|---|---:|---:|---|
| `customers` | 1,836 | 3 | One customer record |
| `products` | 42 | 4 | One product |
| `orders` | 6,719 | 7 | One order |
| `order_items` | 26,558 | 4 | One product line within an order |
| **Total** | **35,155** | **18** | |

Counts refer to the original source files before cleaning. Duplicate records are deliberately included in the generated raw data.

**Observation period:** January–October 2026.

The generated CSV files are created locally in the `data/` folder when the Python generator is run. They are not included in this repository by default.

---

## 7. Skills shown in this project

| Skill | Where it is demonstrated |
|---|---|
| SQL: joins, CTEs, window functions, views and data types | `sql/03_clean.sql` to `sql/05_analysis.sql` |
| Data profiling and cleaning | `sql/02_profile.sql`, `sql/03_clean.sql` |
| Data modelling: table grain and relationships | Analytical views and Power BI model |
| Power BI and DAX: measures, KPI cards and interactive reports | `powerbi/CommerceScope.pbix` |
| Python: data generation, pandas and exploratory analysis | `python/` |
| Data validation and quality control | `sql/06_validation_checks.sql` |
| Business understanding and analytical thinking | Business questions and BRD |
| Business communication | Findings, recommendations and dashboard |
| Documentation and version control | README and GitHub repository |

---

## 8. Run it yourself


**You need:**

- Python 3.10 or newer.
- Microsoft SQL Server 2017 or newer (SQL Server Express is suitable).
- SQL Server Management Studio (SSMS).
- Power BI Desktop (Windows).
- Microsoft ODBC Driver for SQL Server for Python-to-SQL Server connectivity, if running the optional Python database connection code.


### 1. Get the project

```bash
git clone https://github.com/abhi-Udnoor/Retail-sales-customer-intelligence.git
cd Retail-sales-customer-intelligence
```

Alternatively, select **Code → Download ZIP** on GitHub and extract the project folder.

### 2. Set up Python

Create and activate a virtual environment:

```bash
python -m venv .venv
.venv\Scripts\activate
```

Install the required packages:

```bash
pip install -r requirements.txt
```

### 3. Generate the data

Run the generator from the project root folder:

```bash
python python/01_generate_data.py
```

The script generates four CSV files in the local `data/` folder:

- `customers.csv`
- `products.csv`
- `orders.csv`
- `order_items.csv`

Expected original row counts:

| File | Rows |
|---|---:|
| customers | 1,836 |
| products | 42 |
| orders | 6,719 |
| order_items | 26,558 |

### 4. Load the raw data (SSMS)

1. Open SQL Server Management Studio.
2. Connect to your SQL Server instance.
3. Open `sql/01_load_raw.sql`.
4. Check and update the file paths used by the data-loading statements so they point to your local `data/` folder.
5. Execute the script.

The script is designed to load the source files into the `FreshBoxDB` database and its data schemas.

**Important:** SQL Server must be able to access the CSV file paths. If file permissions prevent loading, use a folder that the SQL Server service account can read and update the paths accordingly.

### 5. Profile, clean and build the views

Execute the SQL scripts in this order:

1. `sql/02_profile.sql` — inspect the data-quality results.
2. `sql/03_clean.sql` — create the cleaned analytical tables.
3. `sql/04_create_views.sql` — create the analytical views.

Read the profiling results before proceeding. The purpose is to understand the issues, not simply to run the scripts without reviewing the output.

### 6. Run the analysis

Execute:

```text
sql/05_analysis.sql
```

The script returns the results for the five business questions.

For example, the generated dataset produces approximately:

- 29.27% late delivery rate for evening orders.
- 12.08% late delivery rate for day orders.

Your results should match when using the same generated data and project logic.

### 7. Python analysis (optional)

Open:

```text
python/02_analysis.ipynb
```

Run the notebook cells to explore the dataset and its patterns.

This notebook is supplementary. It does not currently provide a completed independent connection to SQL Server for validating the SQL views.

### 8. Open the dashboard

1. Open `powerbi/CommerceScope.pbix` in Power BI Desktop.
2. If necessary, update the SQL Server data source to your own server and the database `FreshBoxDB`.
3. Apply the data-source changes.
4. Refresh the report.

The report contains all five dashboard pages, the DAX measures, visuals and data model.

### 9. Validate

Execute:

```text
sql/06_validation_checks.sql
```

Compare the SQL outputs with the Power BI report using the same data and filter context.

With all report filters cleared, key reference figures include:

| Metric | Reference result |
|---|---:|
| Total Revenue | 4,300,562.80 |
| Delivered Orders | 6,364 |
| Average Order Value | 675.76 |
| Late Delivery Rate | 19.71% |
| Average Delay for Late Orders | 40.23 minutes |
| 60-Day Repeat-Purchase Rate | 72.8% |

The revenue amount is displayed as Kč in the Power BI report. It should be understood as the project's displayed reporting unit, not evidence of an independently verified real-world currency.

---

## 9. Limitations and next steps

### Limitations

- **Synthetic data:** FreshBox is fictional. Results demonstrate the analytical workflow, not real business performance.
- **Limited observation period:** The dataset covers January to October 2026.
- **Delivery classification:** 63 delivered orders do not have usable delivery timestamps and cannot be classified as late or on time.
- **Missing ratings:** Customer ratings are not available for every delivered order. Rating averages use valid ratings only.
- **Repeat-purchase eligibility:** The 60-day analysis includes only customers with a complete observation window.
- **No cost information:** The project cannot calculate profit, product margins or actual logistics costs.
- **No causal proof:** Differences in ratings and repeat purchasing are observed associations, not proof that late delivery caused the differences.
- **Python validation:** The Python-to-SQL Server connection was not completed, so Python is not presented as an independent validation of the SQL and Power BI results.
- **Relational model:** The Power BI report uses a simple relational model rather than a dedicated star schema.

### Next steps

- Develop a dedicated star-schema model with fact and dimension tables.
- Resolve the Python-to-SQL Server connection and add independent validation of selected analytical results.
- Explore customer and product trends in more detail to investigate the revenue decline after August.
- Extend the analysis with product cost and operational cost data if those become available.
- Investigate delivery performance over a longer observation period.

These are possible improvements, not features claimed as already implemented.

---

## 10. Repository structure

```text
Retail-sales-customer-intelligence/
│
├── README.md
├── requirements.txt
├── .gitignore
│
├── data/
│   └── README.md
│
├── docs/
│   └── CommerceScope_BRD.md
│
├── python/
│   ├── 01_generate_data.py
│   ├── 02_analysis.ipynb
│   └── README.md
│
├── sql/
│   ├── 01_load_raw.sql
│   ├── 02_profile.sql
│   ├── 03_clean.sql
│   ├── 04_create_views.sql
│   ├── 05_analysis.sql
│   ├── 06_validation_checks.sql
│   └── README.md
│
├── powerbi/
│   ├── CommerceScope.pbix
│   └── README.md
│
└── screenshots/
    ├── 01_home.png
    ├── 02_sales_analytics.png
    ├── 03_delivery_analytics.png
    ├── 04_customer_analytics.png
    ├── 05_product_analytics.png
    ├── data_model.png
    └── README.md
```

The generated CSV files are created locally in `data/` when the generator runs and are not committed to the repository by default.

---

## 11. Key terms in plain English

| Term | Meaning |
|---|---|
| **KPI** | A key number used to understand business performance, such as late delivery rate. |
| **Raw layer** | The original source data preserved before cleaning. |
| **Clean layer** | Data that has been standardised and prepared for analysis. |
| **Data profiling** | Investigating a dataset to understand its structure, quality and potential problems. |
| **Data cleaning** | Correcting or handling data-quality problems before analysis. |
| **View** | A saved SQL query that presents data in a reusable structure. |
| **Grain** | What one row in a table represents, such as one order or one product line. |
| **CTE** | A named temporary query result used to organise a larger SQL query. |
| **Window function** | An SQL calculation across related rows, useful for ranking and comparing records. |
| **DAX** | The formula language used to create calculations and measures in Power BI. |
| **Data model** | The tables and relationships that determine how data is connected in Power BI. |
| **Validation** | Checking that calculations and reported results are correct and consistent. |
| **Late delivery rate** | The percentage of assessable delivered orders classified as late. |
| **60-day repeat-purchase rate** | The percentage of eligible customers who place another order within 60 days of their first delivered order. |
| **Star schema** | A data-modelling structure with central fact tables connected to descriptive dimension tables. |

---

## 12. About me

I'm Abhijeet Udnoor, a graduate in Environmental and Sustainability Engineering from the University of Chemistry and Technology, Prague (UCT Prague), currently transitioning into the field of data analytics.

During my previous experience as a laboratory researcher, I generated, collected and worked with extensive experimental datasets. This experience developed my interest in working with data, identifying patterns and drawing meaningful insights, which inspired my transition into data analytics.

I'm looking for opportunities as a Junior Data Analyst or in a related entry-level analytics role in Prague, where I can apply my analytical skills, continue learning and contribute to data-driven decision-making.

- **LinkedIn:** [linkedin.com/in/abhijeet-udnoor-09088b351](https://www.linkedin.com/in/abhijeet-udnoor-09088b351)
- **Email:** [abhijeetudnoor1997@gmail.com](mailto:abhijeetudnoor1997@gmail.com)
