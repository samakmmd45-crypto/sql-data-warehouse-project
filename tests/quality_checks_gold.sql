/*
===============================================================================
Quality Checks: Gold Layer
===============================================================================
Purpose:
    Validates the integrity of the gold views:
      - surrogate keys are unique and not NULL
      - business keys are not duplicated
      - the fact table connects to both dimensions
      - values are consistent and row counts match silver

Usage:
    Run after scripts/gold/ddl_gold.sql.
    "Expectation: no results" means any returned row is a problem.
===============================================================================
*/

USE datawarehouse;
GO

-- =============================================================================
-- gold.dim_customers
-- =============================================================================

-- Views are not empty. Expectation: every count is greater than 0
SELECT
    (SELECT COUNT(*) FROM gold.dim_customers) AS customers_rows,
    (SELECT COUNT(*) FROM gold.dim_products)  AS products_rows,
    (SELECT COUNT(*) FROM gold.fact_sales)    AS sales_rows;

-- Surrogate key uniqueness. Expectation: no results
SELECT customer_key, COUNT(*) AS cnt
FROM gold.dim_customers
GROUP BY customer_key
HAVING COUNT(*) > 1 OR customer_key IS NULL;

-- Business key duplicates after the joins. Expectation: no results
SELECT customer_id, COUNT(*) AS cnt
FROM gold.dim_customers
GROUP BY customer_id
HAVING COUNT(*) > 1 OR customer_id IS NULL;

-- Standardized values. Expectation: Male, Female, n/a only
SELECT DISTINCT gender FROM gold.dim_customers;

-- ERP join coverage. Expectation: missing counts far below total_rows
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END)   AS missing_country,
    SUM(CASE WHEN birthdate IS NULL THEN 1 ELSE 0 END) AS missing_birthdate
FROM gold.dim_customers;

-- =============================================================================
-- gold.dim_products
-- =============================================================================

-- Surrogate key uniqueness. Expectation: no results
SELECT product_key, COUNT(*) AS cnt
FROM gold.dim_products
GROUP BY product_key
HAVING COUNT(*) > 1 OR product_key IS NULL;

-- One current row per product. Expectation: no results
SELECT product_number, COUNT(*) AS cnt
FROM gold.dim_products
GROUP BY product_number
HAVING COUNT(*) > 1 OR product_number IS NULL;

-- Products without a category. Expectation: no results (review any returned)
SELECT DISTINCT category_id
FROM gold.dim_products
WHERE category IS NULL;

-- =============================================================================
-- gold.fact_sales
-- =============================================================================

-- Connection between fact and dimensions. Expectation: no results
SELECT f.*
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_customers AS c
    ON f.customer_key = c.customer_key
LEFT JOIN gold.dim_products AS p
    ON f.product_key = p.product_key
WHERE c.customer_key IS NULL
   OR p.product_key IS NULL;

-- Row count matches silver. Expectation: difference = 0
SELECT
    (SELECT COUNT(*) FROM silver.crm_sales_details)
  - (SELECT COUNT(*) FROM gold.fact_sales) AS difference;

-- Date order. Expectation: no results
SELECT *
FROM gold.fact_sales
WHERE order_date > shipping_date
   OR order_date > due_date;

-- Sales = quantity * price, all positive. Expectation: no results
SELECT *
FROM gold.fact_sales
WHERE sales_amount IS NULL OR quantity IS NULL OR price IS NULL
   OR sales_amount <= 0 OR quantity <= 0 OR price <= 0
   OR sales_amount <> quantity * price;
GO

