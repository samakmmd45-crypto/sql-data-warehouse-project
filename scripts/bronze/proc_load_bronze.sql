/*
===============================================================================
Stored Procedure: bronze.load_bronze (Source CSV -> Bronze)
===============================================================================
Purpose:
    Full load: truncates each bronze table, then bulk inserts its CSV file.
    Prints row counts and load durations.

Usage:
    EXEC bronze.load_bronze;
    Change the C:\sql\datasets\ paths to where the CSV files are on your server.
===============================================================================
*/

USE datawarehouse;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @start_time DATETIME, @end_time DATETIME,
            @batch_start_time DATETIME, @batch_end_time DATETIME,
            @rows INT;

    BEGIN TRY
        SET @batch_start_time = GETDATE();
        PRINT '================================================';
        PRINT 'Loading Bronze Layer';
        PRINT '================================================';

        -- ===== CRM =====
        PRINT '--- Loading CRM Tables ---';

        SET @start_time = GETDATE();
        PRINT '>> Loading: bronze.crm_cust_info';
        TRUNCATE TABLE bronze.crm_cust_info;
        BULK INSERT bronze.crm_cust_info
        FROM 'C:\sql\datasets\source_crm\cust_info.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
        SELECT @rows = COUNT(*) FROM bronze.crm_cust_info;
        SET @end_time = GETDATE();
        PRINT '   Rows Loaded  : ' + CAST(@rows AS NVARCHAR);
        PRINT '   Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';

        SET @start_time = GETDATE();
        PRINT '>> Loading: bronze.crm_prd_info';
        TRUNCATE TABLE bronze.crm_prd_info;
        BULK INSERT bronze.crm_prd_info
        FROM 'C:\sql\datasets\source_crm\prd_info.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
        SELECT @rows = COUNT(*) FROM bronze.crm_prd_info;
        SET @end_time = GETDATE();
        PRINT '   Rows Loaded  : ' + CAST(@rows AS NVARCHAR);
        PRINT '   Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';

        SET @start_time = GETDATE();
        PRINT '>> Loading: bronze.crm_sales_details';
        TRUNCATE TABLE bronze.crm_sales_details;
        BULK INSERT bronze.crm_sales_details
        FROM 'C:\sql\datasets\source_crm\sales_details.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
        SELECT @rows = COUNT(*) FROM bronze.crm_sales_details;
        SET @end_time = GETDATE();
        PRINT '   Rows Loaded  : ' + CAST(@rows AS NVARCHAR);
        PRINT '   Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';

        -- ===== ERP =====
        PRINT '--- Loading ERP Tables ---';

        SET @start_time = GETDATE();
        PRINT '>> Loading: bronze.erp_cust_AZ12';
        TRUNCATE TABLE bronze.erp_cust_AZ12;
        BULK INSERT bronze.erp_cust_AZ12
        FROM 'C:\sql\datasets\source_erp\CUST_AZ12.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
        SELECT @rows = COUNT(*) FROM bronze.erp_cust_AZ12;
        SET @end_time = GETDATE();
        PRINT '   Rows Loaded  : ' + CAST(@rows AS NVARCHAR);
        PRINT '   Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';

        SET @start_time = GETDATE();
        PRINT '>> Loading: bronze.erp_loc_A101';
        TRUNCATE TABLE bronze.erp_loc_A101;
        BULK INSERT bronze.erp_loc_A101
        FROM 'C:\sql\datasets\source_erp\LOC_A101.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
        SELECT @rows = COUNT(*) FROM bronze.erp_loc_A101;
        SET @end_time = GETDATE();
        PRINT '   Rows Loaded  : ' + CAST(@rows AS NVARCHAR);
        PRINT '   Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';

        SET @start_time = GETDATE();
        PRINT '>> Loading: bronze.erp_PX_CAT_G1V2';
        TRUNCATE TABLE bronze.erp_PX_CAT_G1V2;
        BULK INSERT bronze.erp_PX_CAT_G1V2
        FROM 'C:\sql\datasets\source_erp\PX_CAT_G1V2.csv'
        WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
        SELECT @rows = COUNT(*) FROM bronze.erp_PX_CAT_G1V2;
        SET @end_time = GETDATE();
        PRINT '   Rows Loaded  : ' + CAST(@rows AS NVARCHAR);
        PRINT '   Load Duration: ' + CAST(DATEDIFF(SECOND, @start_time, @end_time) AS NVARCHAR) + ' seconds';

        SET @batch_end_time = GETDATE();
        PRINT '================================================';
        PRINT 'Loading Bronze Layer is Completed';
        PRINT '   Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' seconds';
        PRINT '================================================';
    END TRY
    BEGIN CATCH
        PRINT '================================================';
        PRINT 'ERROR OCCURRED DURING LOADING BRONZE LAYER';
        PRINT 'Error Message: ' + ERROR_MESSAGE();
        PRINT 'Error Number : ' + CAST(ERROR_NUMBER() AS NVARCHAR);
        PRINT 'Error State  : ' + CAST(ERROR_STATE() AS NVARCHAR);
        PRINT '================================================';
        THROW;  -- re-raise so the caller knows the load failed
    END CATCH
END;
go
