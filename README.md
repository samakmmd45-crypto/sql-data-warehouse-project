# SQL Data Warehouse Project

A data warehouse built with T-SQL on SQL Server to store, clean and analyze CRM and ERP data.

## Overview

This project implements a data warehouse using the Medallion architecture
(Bronze, Silver, Gold). It loads raw CSV files, cleans and standardizes them,
and exposes a star schema for reporting and analysis.

## Project Structure

```text
sql-data-warehouse-project/
├── dataset/     # Source CSV files
├── scripts/     # SQL scripts for each layer
├── tests/       # Data quality checks
└── README.md    # Project documentation
```

## Features

- **Dimensional modeling:** star schema with two dimensions and one fact
- **ETL process:** stored procedures that load the Bronze and Silver layers
- **Data cleaning:** deduplication, standardization and value correction
- **Data quality testing:** checks for the Silver and Gold layers
- **Error handling:** `TRY...CATCH`, with a transaction in the Silver load

## Prerequisites

- SQL Server 2017 or later (Express is enough)
- SQL Server Management Studio (SSMS)

## Getting Started

### 1. Prepare the data

Copy the files from `dataset/` to your machine:

- `C:\sql\datasets\source_crm\`: `cust_info`, `prd_info`, `sales_details`
- `C:\sql\datasets\source_erp\`: `CUST_AZ12`, `LOC_A101`, `PX_CAT_G1V2`

### 2. Run the scripts

1. `scripts/init_database.sql`
2. `scripts/bronze/ddl_bronze.sql`
3. `scripts/bronze/proc_load_bronze.sql`, then `EXEC bronze.load_bronze;`
4. `scripts/silver/ddl_silver.sql`
5. `scripts/silver/proc_load_silver.sql`, then `EXEC silver.load_silver;`
6. `scripts/gold/ddl_gold.sql`

### 3. Validate

Run the scripts in `tests/`.

## Data Warehouse Design

| Layer  | Type   | Purpose                        |
|--------|--------|--------------------------------|
| Bronze | Tables | Raw data, loaded as is         |
| Silver | Tables | Cleaned and standardized data  |
| Gold   | Views  | Business-ready star schema     |

**Gold layer:**

- `gold.dim_customers`: customer details
- `gold.dim_products`: current products and categories
- `gold.fact_sales`: sales transactions

## Usage Example

Total sales and customers by month and category:

```sql
SELECT
    YEAR(f.order_date)             AS order_year,
    MONTH(f.order_date)            AS order_month,
    p.category,
    SUM(f.sales_amount)            AS total_sales,
    COUNT(DISTINCT f.customer_key) AS unique_customers
FROM gold.fact_sales AS f
JOIN gold.dim_products AS p
    ON f.product_key = p.product_key
WHERE f.order_date IS NOT NULL
GROUP BY YEAR(f.order_date), MONTH(f.order_date), p.category
ORDER BY order_year, order_month;
```
