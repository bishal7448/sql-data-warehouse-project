/*
=============================================================
Quality Checks: Bronze Layer
=============================================================
Script Purpose:
    This script performs data quality checks and data profiling
    on raw tables in the 'bronze' schema.
    These checks help identify data anomalies, inconsistencies, 
    unwanted spaces, nulls, duplicates, and invalid formats before 
    transforming data into the Silver layer.

Usage:
    Run these queries to explore raw data quality issues in Bronze.
=============================================================
*/

-- =============================================================
-- Quality Checks: bronze.crm_cust_info
-- =============================================================

-- Check for NULLs or Duplicates in Primary Key
-- Expectation: No duplicates or NULLs in 'cst_id'
SELECT
    cst_id,
    COUNT(*) AS duplicate_count
FROM 
    bronze.crm_cust_info
GROUP BY 
    cst_id
HAVING 
    COUNT(*) > 1 OR cst_id IS NULL;

-- Check for Unwanted Leading or Trailing Spaces
-- Expectation: No result
SELECT
    cst_key
FROM
    bronze.crm_cust_info
WHERE 
    cst_key != TRIM(cst_key);

SELECT
    cst_firstname
FROM
    bronze.crm_cust_info
WHERE 
    cst_firstname != TRIM(cst_firstname);

SELECT
    cst_lastname
FROM
    bronze.crm_cust_info
WHERE 
    cst_lastname != TRIM(cst_lastname);

SELECT
    cst_marital_status
FROM
    bronze.crm_cust_info
WHERE 
    cst_marital_status != TRIM(cst_marital_status);

SELECT
    cst_gndr
FROM
    bronze.crm_cust_info
WHERE 
    cst_gndr != TRIM(cst_gndr);

-- Data Standardization & Consistency Checks
SELECT
    DISTINCT cst_marital_status
FROM
    bronze.crm_cust_info;

SELECT
    DISTINCT cst_gndr
FROM
    bronze.crm_cust_info;


-- =============================================================
-- Quality Checks: bronze.crm_prd_info
-- =============================================================

-- Check for NULLs or Duplicates in Primary Key
-- Expectation: No result
SELECT
    prd_id,
    COUNT(*) AS duplicate_count
FROM 
    bronze.crm_prd_info
GROUP BY 
    prd_id
HAVING 
    COUNT(*) > 1 OR prd_id IS NULL;

-- Check for Unwanted Leading or Trailing Spaces
-- Expectation: No result
SELECT
    prd_nm
FROM
    bronze.crm_prd_info
WHERE 
    prd_nm != TRIM(prd_nm);

-- Check for NULL or Negative Numbers in Cost
-- Expectation: No result
SELECT
    prd_cost
FROM
    bronze.crm_prd_info
WHERE
    prd_cost < 0
    OR prd_cost IS NULL;

-- Data Standardization & Consistency Checks
SELECT
    DISTINCT prd_line
FROM
    bronze.crm_prd_info;

-- Check for Invalid Date Orders (End Date before Start Date)
-- Expectation: No result
SELECT
    *
FROM
    bronze.crm_prd_info
WHERE 
    prd_end_dt < prd_start_dt;


-- =============================================================
-- Quality Checks: bronze.crm_sales_details
-- =============================================================

-- Check for Unwanted Leading or Trailing Spaces
-- Expectation: No result
SELECT
    sls_ord_num
FROM
    bronze.crm_sales_details
WHERE 
    sls_ord_num != TRIM(sls_ord_num);

-- Check for Invalid Dates (Zero, Invalid Length, or Out of Bounds)
SELECT
    NULLIF(sls_order_dt, 0) AS sls_order_dt
FROM
    bronze.crm_sales_details
WHERE
    sls_order_dt <= 0
    OR LEN(NULLIF(sls_order_dt, 0)) <> 8
    OR NULLIF(sls_order_dt, 0) > 20500101
    OR NULLIF(sls_order_dt, 0) < 19000101;

-- Check for Invalid Date Orders (Order Date after Shipping or Due Date)
-- Expectation: No result
SELECT
    *
FROM
    bronze.crm_sales_details
WHERE
    sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt;

-- Check Data Consistency: Between Sales, Quantity, and Price
-- Formula: Sales = Quantity * Price
-- Expectation: Values must not be NULL, zero, or negative.
SELECT
    sls_sales,
    sls_quantity,
    sls_price
FROM
    bronze.crm_sales_details
WHERE 
    sls_sales <> sls_quantity * sls_price
    OR sls_sales IS NULL
    OR sls_sales <= 0
    OR sls_quantity IS NULL
    OR sls_quantity <= 0
    OR sls_price IS NULL
    OR sls_price <= 0
ORDER BY
    sls_sales, sls_quantity, sls_price;


-- =============================================================
-- Quality Checks: bronze.erp_cust_az12
-- =============================================================

-- Identify Out-of-Range Dates (Future Birthdates)
SELECT
    CASE
        WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
        ELSE cid
    END AS cid,
    bdate,
    gen
FROM 
    bronze.erp_cust_az12
WHERE bdate > GETDATE();

-- Data Standardization & Consistency Checks
SELECT DISTINCT
    gen
FROM 
    bronze.erp_cust_az12;


-- =============================================================
-- Quality Checks: bronze.erp_loc_a101
-- =============================================================

-- Data Standardization & Consistency Checks
SELECT DISTINCT
    cntry
FROM
    bronze.erp_loc_a101
ORDER BY
    cntry;
