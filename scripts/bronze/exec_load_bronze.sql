/*
=============================================================
Execute Bronze Layer Load
=============================================================
Script Purpose:
    This script executes the 'bronze.load_bronze' stored procedure
    to truncate and ingest raw data into the Bronze layer tables.

Usage:
    Run this script in SSMS to execute the entire Bronze ETL load.
=============================================================
*/

-- Execute the stored procedure to load all Bronze tables
EXEC bronze.load_bronze;
GO
