/*
===============================================================================
Stored Procedure: silver.load_silver (Bronze -> Silver)
===============================================================================
Purpose:
    Cleans, standardizes and deduplicates bronze data. The whole load runs in
    one transaction, so a failure leaves the previous data in place.

Usage:
    EXEC silver.load_silver;
===============================================================================
*/

USE datawarehouse;
GO

CREATE OR ALTER PROCEDURE silver.load_silver AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @start DATETIME2 = SYSDATETIME();

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1) Customers: remove duplicates, trim, decode values
        TRUNCATE TABLE silver.crm_cust_info;
        INSERT INTO silver.crm_cust_info
            (cst_id, cst_key, cst_firstname, cst_lastname,
             cst_marital_status, cst_gndr, cst_create_date)
        SELECT
            cst_id,
            cst_key,
            TRIM(cst_firstname),
            TRIM(cst_lastname),
            CASE UPPER(TRIM(cst_marital_status))
                WHEN 'S' THEN 'Single'
                WHEN 'M' THEN 'Married'
                ELSE 'n/a'
            END,
            CASE UPPER(TRIM(cst_gndr))
                WHEN 'F' THEN 'Female'
                WHEN 'M' THEN 'Male'
                ELSE 'n/a'
            END,
            cst_create_date
        -- A customer can appear more than once: keep the latest record
        FROM (
            SELECT *,
                   ROW_NUMBER() OVER (PARTITION BY cst_id
                                      ORDER BY cst_create_date DESC) AS rn
            FROM bronze.crm_cust_info
            WHERE cst_id IS NOT NULL
        ) t
        WHERE rn = 1;

        -- 2) Products: split key, decode line, fix end date
        TRUNCATE TABLE silver.crm_prd_info;
        INSERT INTO silver.crm_prd_info
            (prd_id, cat_id, prd_key, prd_nm, prd_cost,
             prd_line, prd_start_dt, prd_end_dt)
        SELECT
            prd_id,
            -- First 5 characters are the category id, in the ERP format (_)
            REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_'),
            SUBSTRING(prd_key, 7, LEN(prd_key)),
            prd_nm,
            ISNULL(prd_cost, 0),
            CASE UPPER(TRIM(prd_line))
                WHEN 'M' THEN 'Mountain'
                WHEN 'R' THEN 'Road'
                WHEN 'S' THEN 'Other Sales'
                WHEN 'T' THEN 'Touring'
                ELSE 'n/a'
            END,
            prd_start_dt,
            -- A version ends the day before the next one starts (NULL = current)
            DATEADD(DAY, -1,
                LEAD(prd_start_dt) OVER (PARTITION BY prd_key
                                         ORDER BY prd_start_dt))
        FROM bronze.crm_prd_info;

        -- 3) Sales: convert dates, fix sales and price
        TRUNCATE TABLE silver.crm_sales_details;
        INSERT INTO silver.crm_sales_details
            (sls_ord_num, sls_prd_key, sls_cust_id, sls_order_dt,
             sls_ship_dt, sls_due_dt, sls_sales, sls_quantity, sls_price)
        SELECT
            sls_ord_num,
            sls_prd_key,
            sls_cust_id,
            CASE WHEN LEN(sls_order_dt) = 8
                 THEN TRY_CONVERT(DATE, CONVERT(CHAR(8), sls_order_dt), 112) END,
            CASE WHEN LEN(sls_ship_dt) = 8
                 THEN TRY_CONVERT(DATE, CONVERT(CHAR(8), sls_ship_dt), 112) END,
            CASE WHEN LEN(sls_due_dt) = 8
                 THEN TRY_CONVERT(DATE, CONVERT(CHAR(8), sls_due_dt), 112) END,
            -- Recalculate sales when it is missing, not positive, or disagrees
            -- with a usable price (a zero price must not wipe a valid total)
            CASE WHEN sls_sales IS NULL OR sls_sales <= 0
                   OR sls_sales <> sls_quantity * NULLIF(ABS(sls_price), 0)
                 THEN sls_quantity * NULLIF(ABS(sls_price), 0)
                 ELSE sls_sales
            END,
            sls_quantity,
            COALESCE(NULLIF(ABS(sls_price), 0),
                     ABS(sls_sales) / NULLIF(sls_quantity, 0))
        FROM bronze.crm_sales_details;

        -- 4) ERP customers: match CRM keys, reject future birthdates
        TRUNCATE TABLE silver.erp_cust_AZ12;
        INSERT INTO silver.erp_cust_AZ12 (CID, BDATE, GEN)
        SELECT
            CASE WHEN CID LIKE 'NAS%' THEN SUBSTRING(CID, 4, LEN(CID))
                 ELSE CID END,
            CASE WHEN BDATE > GETDATE() THEN NULL ELSE BDATE END,
            CASE
                WHEN UPPER(TRIM(REPLACE(GEN, CHAR(13), ''))) IN ('F', 'FEMALE') THEN 'Female'
                WHEN UPPER(TRIM(REPLACE(GEN, CHAR(13), ''))) IN ('M', 'MALE') THEN 'Male'
                ELSE 'n/a'
            END
        FROM bronze.erp_cust_AZ12;

        -- 5) ERP locations: CHAR(13) removes the Windows line ending left by BULK INSERT
        TRUNCATE TABLE silver.erp_loc_A101;
        INSERT INTO silver.erp_loc_A101 (CID, CNTRY)
        SELECT
            REPLACE(CID, '-', ''),
            CASE
                WHEN c.cntry = 'DE' THEN 'Germany'
                WHEN c.cntry IN ('US', 'USA') THEN 'United States'
                WHEN c.cntry IS NULL OR c.cntry = '' THEN 'n/a'
                ELSE c.cntry
            END
        FROM bronze.erp_loc_A101
        CROSS APPLY (SELECT TRIM(REPLACE(CNTRY, CHAR(13), '')) AS cntry) c;

        -- 6) Product categories
        TRUNCATE TABLE silver.erp_PX_CAT_G1V2;
        INSERT INTO silver.erp_PX_CAT_G1V2 (ID, CAT, SUBCAT, MAINTENANCE)
        SELECT ID, CAT, SUBCAT, TRIM(REPLACE(MAINTENANCE, CHAR(13), ''))
        FROM bronze.erp_PX_CAT_G1V2;

        COMMIT TRANSACTION;
        PRINT 'Silver loaded in '
              + CAST(DATEDIFF(SECOND, @start, SYSDATETIME()) AS VARCHAR(10))
              + ' seconds';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO

