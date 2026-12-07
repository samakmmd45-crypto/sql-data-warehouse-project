create or alter procedure bronze.load_bronze as
begin
    declare @start_time datetime, @end_time datetime,
            @batch_start_time datetime, @batch_end_time datetime,
            @rows int;

    begin try
        set @batch_start_time = getdate();
        print '================================================';
        print 'Loading Bronze Layer';
        print '================================================';

        -- ===== CRM =====
        print '--- Loading CRM Tables ---';

        set @start_time = getdate();
        print '>> Loading: bronze.crm_cust_info';
        truncate table bronze.crm_cust_info;
        bulk insert bronze.crm_cust_info
        from 'C:\sql\datasets\source_crm\cust_info.csv'
        with (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
        select @rows = count(*) from bronze.crm_cust_info;
        set @end_time = getdate();
        print '   Rows Loaded  : ' + cast(@rows as nvarchar);
        print '   Load Duration: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + ' seconds';

        set @start_time = getdate();
        print '>> Loading: bronze.crm_prd_info';
        truncate table bronze.crm_prd_info;
        bulk insert bronze.crm_prd_info
        from 'C:\sql\datasets\source_crm\prd_info.csv'
        with (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
        select @rows = count(*) from bronze.crm_prd_info;
        set @end_time = getdate();
        print '   Rows Loaded  : ' + cast(@rows as nvarchar);
        print '   Load Duration: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + ' seconds';

        set @start_time = getdate();
        print '>> Loading: bronze.crm_sales_details';
        truncate table bronze.crm_sales_details;
        bulk insert bronze.crm_sales_details
        from 'C:\sql\datasets\source_crm\sales_details.csv'
        with (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
        select @rows = count(*) from bronze.crm_sales_details;
        set @end_time = getdate();
        print '   Rows Loaded  : ' + cast(@rows as nvarchar);
        print '   Load Duration: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + ' seconds';

        -- ===== ERP =====
        print '--- Loading ERP Tables ---';

        set @start_time = getdate();
        print '>> Loading: bronze.erp_cust_AZ12';
        truncate table bronze.erp_cust_AZ12;
        bulk insert bronze.erp_cust_AZ12
        from 'C:\sql\datasets\source_erp\CUST_AZ12.csv'
        with (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
        select @rows = count(*) from bronze.erp_cust_AZ12;
        set @end_time = getdate();
        print '   Rows Loaded  : ' + cast(@rows as nvarchar);
        print '   Load Duration: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + ' seconds';

        set @start_time = getdate();
        print '>> Loading: bronze.erp_loc_A101';
        truncate table bronze.erp_loc_A101;
        bulk insert bronze.erp_loc_A101
        from 'C:\sql\datasets\source_erp\LOC_A101.csv'
        with (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
        select @rows = count(*) from bronze.erp_loc_A101;
        set @end_time = getdate();
        print '   Rows Loaded  : ' + cast(@rows as nvarchar);
        print '   Load Duration: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + ' seconds';

        set @start_time = getdate();
        print '>> Loading: bronze.erp_PX_CAT_G1V2';
        truncate table bronze.erp_PX_CAT_G1V2;
        bulk insert bronze.erp_PX_CAT_G1V2
        from 'C:\sql\datasets\source_erp\PX_CAT_G1V2.csv'
        with (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '0x0a', TABLOCK);
        select @rows = count(*) from bronze.erp_PX_CAT_G1V2;
        set @end_time = getdate();
        print '   Rows Loaded  : ' + cast(@rows as nvarchar);
        print '   Load Duration: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + ' seconds';

        set @batch_end_time = getdate();
        print '================================================';
        print 'Loading Bronze Layer is Completed';
        print '   Total Load Duration: ' + cast(datediff(second, @batch_start_time, @batch_end_time) as nvarchar) + ' seconds';
        print '================================================';
    end try
    begin catch
        print '================================================';
        print 'ERROR OCCURRED DURING LOADING BRONZE LAYER';
        print 'Error Message: ' + error_message();
        print 'Error Number : ' + cast(error_number() as nvarchar);
        print 'Error State  : ' + cast(error_state() as nvarchar);
        print '================================================';
    end catch
end;
go

exec bronze.load_bronze;
