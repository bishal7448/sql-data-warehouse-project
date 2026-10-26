/*
=============================================================
Quality Checks: Silver Layer
=============================================================
Script Purpose:
    This script performs quality assurance checks on cleansed tables 
    in the 'silver' schema to validate data integrity and consistency.
    It verifies:
    - No duplicate or NULL primary keys.
    - No unwanted whitespace in text fields.
    - Cleaned and standardized categorical codes.
    - Referential integrity between related tables.
    - Valid date ranges and chronological order.
    - Consistency across numerical calculations (Sales = Quantity * Price).

Expectation:
    All validation queries should return ZERO rows (clean state).
=============================================================
*/

-- =============================================================
-- Quality Checks: silver.crm_cust_info
-- =============================================================

-- Check for NULLs or Duplicates in Primary Key
-- Expectation: No result
SELECT
    cst_id,
    COUNT(*) AS duplicate_count
FROM 
    silver.crm_cust_info
GROUP BY 
    cst_id
HAVING 
    COUNT(*) > 1 OR cst_id IS NULL;

-- Check for Unwanted Leading or Trailing Spaces
-- Expectation: No result
SELECT
    cst_key
FROM
    silver.crm_cust_info
WHERE 
    cst_key != TRIM(cst_key);

SELECT
    cst_firstname
FROM
    silver.crm_cust_info
WHERE 
    cst_firstname != TRIM(cst_firstname);

SELECT
    cst_lastname
FROM
    silver.crm_cust_info
WHERE 
    cst_lastname != TRIM(cst_lastname);

SELECT
    cst_marital_status
FROM
    silver.crm_cust_info
WHERE 
    cst_marital_status != TRIM(cst_marital_status);

SELECT
    cst_gndr
FROM
    silver.crm_cust_info
WHERE 
    cst_gndr != TRIM(cst_gndr);

-- Data Standardization & Consistency Checks
SELECT
    DISTINCT cst_marital_status
FROM
    silver.crm_cust_info;

SELECT
    DISTINCT cst_gndr
FROM
    silver.crm_cust_info;


-- =============================================================
-- Quality Checks: silver.crm_prd_info
-- =============================================================

-- Check for NULLs or Duplicates in Primary Key
-- Expectation: No result
SELECT
    prd_id,
    COUNT(*) AS duplicate_count
FROM 
    silver.crm_prd_info
GROUP BY 
    prd_id
HAVING 
    COUNT(*) > 1 OR prd_id IS NULL;

-- Check Referential Integrity: Category ID exists in ERP Categories
-- Expectation: No result
SELECT
    prd_id,
    prd_key,
    REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_dt,
    prd_end_dt
FROM
    silver.crm_prd_info
WHERE
    REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') NOT IN (
        SELECT
            DISTINCT id
        FROM
            silver.erp_px_cat_g1v2
    );

-- Check Referential Integrity: Product Key exists in Sales Details
-- Expectation: No result
SELECT
    prd_id,
    prd_key,
    REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,
    REPLACE(SUBSTRING(prd_key, 7, LEN(prd_key)), '-', '') AS prd_key,
    prd_nm,
    prd_cost,
    prd_line,
    prd_start_dt,
    prd_end_dt
FROM
    silver.crm_prd_info
WHERE REPLACE(SUBSTRING(prd_key, 7, LEN(prd_key)), '-', '') NOT IN (
    SELECT
        DISTINCT sls_ord_num
    FROM
        silver.crm_sales_details
);

-- Check for Unwanted Leading or Trailing Spaces
-- Expectation: No result
SELECT
    prd_nm
FROM
    silver.crm_prd_info
WHERE 
    prd_nm != TRIM(prd_nm);

-- Check for NULL or Negative Numbers in Cost
-- Expectation: No result
SELECT
    prd_cost
FROM
    silver.crm_prd_info
WHERE
    prd_cost < 0
    OR prd_cost IS NULL;

-- Data Standardization & Consistency Checks
SELECT
    DISTINCT prd_line
FROM
    silver.crm_prd_info;

-- Check for Invalid Date Orders (End Date before Start Date)
-- Expectation: No result
SELECT
    *
FROM
    silver.crm_prd_info
WHERE 
    prd_end_dt < prd_start_dt;


-- =============================================================
-- Quality Checks: silver.crm_sales_details
-- =============================================================

-- Check for Invalid Date Orders (Order Date after Shipping or Due Date)
-- Expectation: No result
SELECT
    *
FROM
    silver.crm_sales_details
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
    silver.crm_sales_details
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
