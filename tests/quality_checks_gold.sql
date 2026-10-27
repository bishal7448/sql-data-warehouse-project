/*
=============================================================
Quality Checks: Gold Layer
=============================================================
Script Purpose:
    This script performs quality assurance checks to validate the 
    integrity, consistency, and accuracy of the Gold Layer
    (business-ready dimensional model views: dimensions and facts).

    These checks verify:
    - Uniqueness of business and surrogate keys in dimension views.
    - Consistency of data integration rules across sources (e.g., CRM & ERP gender).
    - Referential and foreign key integrity between facts and dimensions.

Usage:
    - Execute these queries to validate that the dimensional model is clean
      and ready for analytical querying and reporting.
=============================================================
*/

-- =============================================================
-- Quality Checks: gold.dim_customers
-- =============================================================

-- Check for NULLs or Duplicates in Customer Identifier (cst_id) after Joining CRM & ERP
-- Expectation: No result (each customer should have exactly one unique record)
SELECT
    t.cst_id,
    COUNT(*) AS duplicate_count
FROM (
    SELECT
        ci.cst_id,
        ci.cst_key,
        ci.cst_firstname,
        ci.cst_lastname,
        ci.cst_marital_status,
        ci.cst_gndr,
        ci.cst_create_date,
        ca.bdate,
        ca.gen,
        la.cntry
    FROM
        silver.crm_cust_info AS ci
    LEFT JOIN 
        silver.erp_cust_az12 AS ca
    ON
        ci.cst_key = ca.cid
    LEFT JOIN
        silver.erp_loc_a101 AS la
    ON
        ci.cst_key = la.cid
) AS t
GROUP BY 
    t.cst_id
HAVING 
    COUNT(*) > 1;

-- Data Integration & Consistency: Gender Harmonization between CRM and ERP Sources
-- Expectation: Verify that the priority logic resolves gender correctly
SELECT DISTINCT
    ci.cst_gndr,
    ca.gen,
    CASE
        WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr
        ELSE ISNULL(ca.gen, 'n/a')
    END AS cst_gndr
FROM
    silver.crm_cust_info AS ci
LEFT JOIN 
    silver.erp_cust_az12 AS ca
ON
    ci.cst_key = ca.cid
LEFT JOIN
    silver.erp_loc_a101 AS la
ON
    ci.cst_key = la.cid
ORDER BY 
    1, 2;


-- =============================================================
-- Quality Checks: gold.dim_products
-- =============================================================

-- Check for NULLs or Duplicates in Product Key (prd_key) for Current Products
-- Expectation: No result (each active product should have exactly one record)
SELECT 
    prd_key,
    COUNT(*) AS duplicate_count
FROM (
    SELECT
        pi.prd_id,
        pi.cat_id,
        pi.prd_key,
        pi.prd_nm,
        pi.prd_cost,
        pi.prd_line,
        pi.prd_start_dt,
        pc.cat,
        pc.subcat,
        pc.maintenance
    FROM
        silver.crm_prd_info AS pi
    LEFT JOIN
        silver.erp_px_cat_g1v2 AS pc
    ON
        pi.cat_id = pc.id
    WHERE
        pi.prd_end_dt IS NULL -- Filter Out All Historical Data
) AS t
GROUP BY 
    prd_key
HAVING 
    COUNT(*) > 1;


-- =============================================================
-- Quality Checks: gold.fact_sales
-- =============================================================

-- Check Foreign Key Integrity (Fact to Dimension Relationships)
-- Expectation: Validate relationship mappings from fact_sales to dim_customers and dim_products
SELECT 
    * 
FROM 
    gold.fact_sales AS f
LEFT JOIN
    gold.dim_customers AS c
ON 
    f.customer_key = c.customer_key
LEFT JOIN
    gold.dim_products AS p
ON 
    f.product_key = p.product_key;