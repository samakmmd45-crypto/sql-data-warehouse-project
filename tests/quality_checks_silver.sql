/*
Quality checks for the Silver layer.
Run after: EXEC silver.load_silver;
Checks marked "Expect: no rows" should return nothing.
*/

-- ========== silver.crm_cust_info ==========
-- Duplicate or NULL primary key. Expect: no rows
SELECT cst_id, COUNT(*) AS cnt
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;

-- Unwanted spaces. Expect: no rows
SELECT *
FROM silver.crm_cust_info
WHERE DATALENGTH(cst_key) <> DATALENGTH(TRIM(cst_key))
   OR DATALENGTH(cst_firstname) <> DATALENGTH(TRIM(cst_firstname))
   OR DATALENGTH(cst_lasttname) <> DATALENGTH(TRIM(cst_lasttname));

-- Review values
SELECT DISTINCT cst_marital_status FROM silver.crm_cust_info;
SELECT DISTINCT cst_gndr FROM silver.crm_cust_info;

-- ========== silver.crm_prd_info ==========
-- Duplicate or NULL primary key. Expect: no rows
SELECT prd_id, COUNT(*) AS cnt
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL;

-- Unwanted spaces. Expect: no rows
SELECT *
FROM silver.crm_prd_info
WHERE DATALENGTH(prd_nm) <> DATALENGTH(TRIM(prd_nm));

-- NULL or negative cost. Expect: no rows
SELECT * FROM silver.crm_prd_info
WHERE prd_cost IS NULL OR prd_cost < 0;

-- End date before start date. Expect: no rows
SELECT * FROM silver.crm_prd_info
WHERE prd_end_dt < prd_start_dt;

-- Review values
SELECT DISTINCT prd_line FROM silver.crm_prd_info;

-- ========== silver.crm_sales_details ==========
-- Missing or invalid date order. Review any rows
SELECT * FROM silver.crm_sales_details
WHERE sls_order_dt IS NULL
   OR sls_ship_dt IS NULL
   OR sls_due_dt IS NULL
   OR sls_order_dt > sls_ship_dt
   OR sls_order_dt > sls_due_dt;

-- Sales = quantity * price. Expect: no rows
SELECT * FROM silver.crm_sales_details
WHERE sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
   OR sls_sales <= 0 OR sls_quantity <= 0 OR sls_price <= 0
   OR sls_sales <> sls_quantity * sls_price;

-- ========== silver.erp_cust_AZ12 ==========
-- Out of range birthdates. Review any rows
SELECT * FROM silver.erp_cust_AZ12
WHERE BDATE < '1924-01-01' OR BDATE > GETDATE();

-- Review values
SELECT DISTINCT GEN FROM silver.erp_cust_AZ12;

-- ========== silver.erp_loc_A101 ==========
-- Review values
SELECT DISTINCT CNTRY FROM silver.erp_loc_A101 ORDER BY CNTRY;

-- ========== silver.erp_PX_CAT_G1V2 ==========
-- Unwanted spaces. Expect: no rows
SELECT * FROM silver.erp_PX_CAT_G1V2
WHERE DATALENGTH(CAT) <> DATALENGTH(TRIM(CAT))
   OR DATALENGTH(SUBCAT) <> DATALENGTH(TRIM(SUBCAT))
   OR DATALENGTH(MAINTENANCE) <> DATALENGTH(TRIM(MAINTENANCE));

-- Review values
SELECT DISTINCT CAT, SUBCAT, MAINTENANCE FROM silver.erp_PX_CAT_G1V2;
