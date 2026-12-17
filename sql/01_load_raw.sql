
/* =====================================================================
   STEP 1: LOAD RAW DATA
   Database: FreshBoxDB

   PURPOSE:
   Create the SQL Server database structure and import the four
   original CSV datasets into their corresponding raw tables.

   WHY IS THIS STEP IMPORTANT?
   Before analysing data, we need to bring our CSV files into SQL Server.

   We preserve the original data exactly as received so that:
   - Original values remain available for reference.
   - Unexpected formats do not prevent initial data loading.
   - Data cleaning can be performed separately.
   - We can compare cleaned data against the original records.

   =====================================================================
   LOADING STRATEGY:

   1. DATABASE CREATION
      Create FreshBoxDB to store the project datasets.

   2. SCHEMA CREATION
      Create two separate schemas:
      - raw: Stores original, unmodified data.
      - clean: Will store data after cleaning and validation.

   3. RAW TABLE CREATION
      Create one table for each CSV file.
      All columns use NVARCHAR to preserve incoming values as text.

   4. CSV IMPORT
      Import the four CSV files into their corresponding raw tables
      using SQL Server BULK INSERT.

   =====================================================================
   IMPORTANT LOADING RULES:

   - Do not clean or transform data during loading.
   - Do not remove duplicates or missing values.
   - Do not convert dates or prices into numeric/date types.
   - Preserve the original CSV values for later investigation.
   - Update the file paths to match your local computer.

   NOTE:
   NVARCHAR stores text and supports Unicode characters.
   This is useful for preserving Czech characters and other
   international text.

   ===================================================================== */


/* =====================================================================
   1. DATABASE CREATION

   WHAT ARE WE DOING?
   Creating a dedicated SQL Server database named FreshBoxDB.

   WHY?
   A database provides a central location for storing and managing
   all datasets used in the CommerceScope project.

   NOTE:
   CREATE DATABASE creates a new database. If FreshBoxDB already
   exists, SQL Server will return an error.
   ===================================================================== */

CREATE DATABASE FreshBoxDB;
GO

-- Switch the active database context to FreshBoxDB.
USE FreshBoxDB;
GO


/* =====================================================================
   2. SCHEMA CREATION

   WHAT ARE WE DOING?
   Creating two logical sections inside the database.

   WHY?
   Separating original data from cleaned data makes the project
   easier to organise, manage and maintain.

   SCHEMAS:

   raw:
   Stores the original data exactly as received from CSV files.

   clean:
   Will store the cleaned and validated datasets in later steps.

   NOTE:
   A schema is a logical container used to organise database objects.
   ===================================================================== */

CREATE SCHEMA raw;
GO

CREATE SCHEMA clean;
GO


/* =====================================================================
   3. RAW TABLE CREATION

   WHAT ARE WE DOING?
   Creating four tables corresponding to our four CSV datasets.

   WHY?
   Each CSV file contains a different type of business information.
   Separate tables allow us to organise and analyse these datasets.

   TABLES:

   raw.customers:
   Stores customer identifiers, districts and signup dates.

   raw.products:
   Stores product identifiers, names, categories and list prices.

   raw.orders:
   Stores order identifiers, customer references, timestamps,
   order statuses and customer ratings.

   raw.order_items:
   Stores individual products purchased within each order,
   including quantities and unit prices.

   DATA TYPE STRATEGY:

   All columns use NVARCHAR instead of immediately assigning
   numeric or date data types.

   WHY NVARCHAR?
   It allows us to initially load values as text without requiring
   SQL Server to interpret every value during the import process.

   This helps preserve inconsistent dates, decimal separators,
   missing values and other original formatting for investigation.
   ===================================================================== */


-- CUSTOMER TABLE
CREATE TABLE raw.customers (
    customer_id NVARCHAR(50),
    district NVARCHAR(50),
    signup_date NVARCHAR(50)
);


-- PRODUCT TABLE
CREATE TABLE raw.products (
    product_id NVARCHAR(50),
    product_name NVARCHAR(100),
    category NVARCHAR(50),
    list_price NVARCHAR(50)
);


-- ORDERS TABLE
CREATE TABLE raw.orders (
    order_id NVARCHAR(50),
    customer_id NVARCHAR(50),
    ordered_at NVARCHAR(50),
    promised_at NVARCHAR(50),
    delivered_at NVARCHAR(50),
    status NVARCHAR(50),
    rating NVARCHAR(10)
);


-- ORDER ITEMS TABLE
CREATE TABLE raw.order_items (
    order_id NVARCHAR(50),
    product_id NVARCHAR(50),
    quantity NVARCHAR(20),
    unit_price NVARCHAR(50)
);
GO


/* =====================================================================
   4. CSV DATA IMPORT

   WHAT ARE WE DOING?
   Importing the four CSV files into their corresponding raw tables
   using SQL Server BULK INSERT.

   WHY?
   BULK INSERT allows us to load large numbers of records directly
   from CSV files into SQL Server.

   IMPORTANT SETTINGS:

   FORMAT = 'CSV'
   Tells SQL Server that the source files use CSV formatting.

   FIRSTROW = 2
   Starts importing from the second row, skipping the column headers.

   CODEPAGE = '65001'
   Specifies UTF-8 encoding so international characters can be read.

   ROWTERMINATOR = '0x0a'
   Specifies the line-feed character used to identify row endings.

   IMPORTANT:
   SQL Server must be able to access the specified file paths.
   Update the paths below to match the actual CSV locations.

   ===================================================================== */


-- IMPORT CUSTOMERS
BULK INSERT raw.customers
FROM 'C:\data\freshBox prague\freshbox_portfolio\freshbox\data\customers.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a'
);


-- IMPORT PRODUCTS
BULK INSERT raw.products
FROM 'C:\data\freshBox prague\freshbox_portfolio\freshbox\data\products.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a'
);


-- IMPORT ORDERS
BULK INSERT raw.orders
FROM 'C:\data\freshBox prague\freshbox_portfolio\freshbox\data\orders.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a'
);


-- IMPORT ORDER ITEMS
BULK INSERT raw.order_items
FROM 'C:\data\freshBox prague\freshbox_portfolio\freshbox\data\order_items.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    CODEPAGE = '65001',
    ROWTERMINATOR = '0x0a'
);
GO


/* =====================================================================
   END OF STEP 1: LOAD RAW DATA

   EXPECTED RESULT:
   Four raw tables should now contain the records imported from
   their corresponding CSV files.

   NEXT STEP:
   STEP 2: DATA PROFILING

   We will investigate the size, completeness, consistency,
   formats and reliability of the imported datasets.

   IMPORTANT:
   The original raw data remains unchanged by this loading script.
   ===================================================================== */



