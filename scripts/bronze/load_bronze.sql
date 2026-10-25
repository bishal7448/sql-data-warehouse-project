/*
=============================================================
Stored Procedure: Load Bronze Layer (Source -> Bronze)
=============================================================
Script Purpose:
    This stored procedure loads data into the 'bronze' schema from external CSV files. 
    It performs the following actions:
    - Truncates the bronze tables before loading data.
    - Uses the `BULK INSERT` command to load data from CSV files to bronze tables.

Parameters:
    None. 
    This stored procedure does not accept any parameters or return any values.

Usage Example:
    EXEC bronze.load_bronze;
=============================================================
*/

CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
    -- =============================================================
    -- Loading CRM Tables
    -- =============================================================

    -- Loading bronze.crm_cust_info
    TRUNCATE TABLE bronze.crm_cust_info;

    BULK INSERT bronze.crm_cust_info
    FROM 'G:\My Drive\Projects\sql-data-analytics-project\datasets\source_crm\cust_info.csv'
    WITH (
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        TABLOCK
    );

    -- Loading bronze.crm_prd_info
    TRUNCATE TABLE bronze.crm_prd_info;

    BULK INSERT bronze.crm_prd_info
    FROM 'G:\My Drive\Projects\sql-data-analytics-project\datasets\source_crm\prd_info.csv'
    WITH (
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        TABLOCK
    );

    -- Loading bronze.crm_sales_details
    TRUNCATE TABLE bronze.crm_sales_details;

    BULK INSERT bronze.crm_sales_details
    FROM 'G:\My Drive\Projects\sql-data-analytics-project\datasets\source_crm\sales_details.csv'
    WITH (
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        TABLOCK
    );

    -- =============================================================
    -- Loading ERP Tables
    -- =============================================================

    -- Loading bronze.erp_loc_a101
    TRUNCATE TABLE bronze.erp_loc_a101;

    BULK INSERT bronze.erp_loc_a101
    FROM 'G:\My Drive\Projects\sql-data-analytics-project\datasets\source_erp\LOC_A101.csv'
    WITH (
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        TABLOCK
    );

    -- Loading bronze.erp_cust_az12
    TRUNCATE TABLE bronze.erp_cust_az12;

    BULK INSERT bronze.erp_cust_az12
    FROM 'G:\My Drive\Projects\sql-data-analytics-project\datasets\source_erp\CUST_AZ12.csv'
    WITH (
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        TABLOCK
    );

    -- Loading bronze.erp_px_cat_g1v2
    TRUNCATE TABLE bronze.erp_px_cat_g1v2;

    BULK INSERT bronze.erp_px_cat_g1v2
    FROM 'G:\My Drive\Projects\sql-data-analytics-project\datasets\source_erp\PX_CAT_G1V2.csv'
    WITH (
        FIRSTROW = 2,
        FIELDTERMINATOR = ',',
        TABLOCK
    );
END;
GO

-- =============================================================
-- Verification: Check Total Rows Loaded
-- =============================================================

SELECT count(*) AS total_rows_crm_cust_info FROM bronze.crm_cust_info;
SELECT count(*) AS total_rows_crm_prd_info FROM bronze.crm_prd_info;
SELECT count(*) AS total_rows_crm_sales_details FROM bronze.crm_sales_details;
SELECT count(*) AS total_rows_erp_loc_a101 FROM bronze.erp_loc_a101;
SELECT count(*) AS total_rows_erp_cust_az12 FROM bronze.erp_cust_az12;
SELECT count(*) AS total_rows_erp_px_cat_g1v2 FROM bronze.erp_px_cat_g1v2;
GO
