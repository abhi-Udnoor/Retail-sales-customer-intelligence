# SQL Analysis

This folder contains the SQL scripts used to build and analyse the CommerceScope project.

## Scripts

1. **01_load_raw.sql** – Import the original source data into SQL Server.
2. **02_profile.sql** – Explore the data structure, completeness and quality.
3. **03_clean.sql** – Clean and standardise the source data.
4. **04_create_views.sql** – Create reusable analytical views.
5. **05_analysis.sql** – Answer the five business questions using SQL.
6. **06_validation_checks.sql** – Check key analytical results and data consistency.

## Execution order

Run the scripts in the following order:

1. Load the raw data.
2. Profile the data.
3. Clean and prepare the data.
4. Create the analytical views.
5. Perform the business analysis.
6. Validate the key results.

**Note:** The scripts are designed for Microsoft SQL Server. Review the data-loading file paths and update them to match your local environment before execution.
