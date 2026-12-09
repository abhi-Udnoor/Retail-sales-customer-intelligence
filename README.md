# Retail Sales & Customer Intelligence

An end-to-end data analytics portfolio project exploring retail sales performance, customer purchasing behaviour, retention, product profitability and operational efficiency.

## Project Overview

Retail businesses generate large volumes of transactional data. However, extracting reliable business insights requires more than calculating sales totals.

This project aims to transform imperfect retail data into meaningful business intelligence through systematic data assessment, preparation, SQL analysis and interactive visualisation.

Using Python, Microsoft SQL Server and Power BI, the project investigates how a retail business performs financially, how customers behave, which products contribute to profitability, and where operational improvements may be possible.

## Project Objectives

- Assess and improve source-data reliability.
- Analyse sales and financial performance.
- Investigate customer purchasing behaviour.
- Measure customer retention through cohort analysis.
- Evaluate product and category profitability.
- Understand customer value using RFM segmentation.
- Investigate returns, refunds and net revenue.
- Examine operational performance and customer experience.
- Present findings through an interactive Power BI dashboard.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data exploration, preparation and validation |
| Microsoft SQL Server | Data management and business analysis using T-SQL |
| Power BI | Interactive reporting and visualisation |
| GitHub | Version control and project documentation |

## Analytical Roadmap

1. Data Foundations & Integrity Assessment
2. Order Adjustments & Revenue Reconciliation
3. Sales Performance & Financial Trends
4. Customer Behaviour & Purchasing Patterns
5. Customer Retention & Cohort Intelligence
6. Product Performance & Margin Intelligence
7. Customer Value & RFM Profiling
8. Operational & Experience Intelligence

## Dataset

The project uses synthetic retail data based on a reproducible data-generation workflow.

The dataset and its limitations will be documented. Findings will be presented as illustrative analytical results, not evidence about an actual retail company.

## Project Status

Project setup and source-data reproduction are the initial milestones. Further analytical results and dashboard deliverables will be added as they are completed and validated.

## Project Structure

The following represents the planned project architecture. Files and directories will be created progressively as the project develops.
retail-sales-customer-intelligence/


retail-sales-customer-intelligence/
│
├── README.md
├── requirements.txt
├── .gitignore
│
├── scripts/
│   ├── build_source_data.py
│   ├── prepare_retail_data.py
│   ├── derive_business_features.py
│   ├── profile_customer_value.py
│   ├── prepare_reporting_data.py
│   └── run_pipeline.py
│
├── data/
│   ├── README.md
│   ├── raw/
│   ├── processed/
│   └── reporting/
│
├── notebooks/
│   ├── 01_source_data_assessment.ipynb
│   ├── 02_customer_behaviour.ipynb
│   ├── 03_customer_value_profiling.ipynb
│   └── 04_retail_business_intelligence.ipynb
│
├── sql/
│   ├── 01_data_integrity_audit.sql
│   ├── 02_revenue_reconciliation.sql
│   ├── 03_sales_performance.sql
│   ├── 04_customer_behaviour.sql
│   ├── 05_cohort_retention.sql
│   ├── 06_product_margin_analysis.sql
│   ├── 07_customer_value_segments.sql
│   └── 08_operational_performance.sql
│
├── dashboard/
│   ├── dashboard_data/
│   ├── screenshots/
│   ├── powerbi_dashboard_guide.md
│   └── Retail_Sales_Customer_Intelligence.pbix
│
├── reports/
│   ├── executive_summary.md
│   ├── data_dictionary.md
│   ├── business_recommendations.md
│   └── metric_definitions.md
│
└── tests/
    └── test_pipeline.py


## Acknowledgement

The initial project direction and structural inspiration were informed by the following reference repository:

[ E-commerce Revenue & Customer Analytics](https://github.com/ALPHAtech27/ecommerce-revenue-customer-analytics)

This project is independently implemented, with its own data-generation workflow, validation procedures, analytical methods and business conclusions.


The project is organised into separate directories to maintain a clear workflow, improve reproducibility and make the analytical process easy to navigate.

This repository is an independently developed portfolio project. Its implementation, documentation, validation and analytical conclusions will be developed and reviewed independently.
