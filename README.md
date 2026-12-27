# 🏢 Modern Data Warehouse & ETL Project (SQL Server)

[![SQL Server](https://img.shields.io/badge/Database-SQL%20Server-CC292B?style=flat&logo=microsoftsqlserver&logoColor=white)](https://www.microsoft.com/sql-server)
[![T-SQL](https://img.shields.io/badge/Language-T--SQL-blue?style=flat)](https://docs.microsoft.com/sql/t-sql)
[![Architecture](https://img.shields.io/badge/Architecture-Medallion%20(Bronze%2FSilver%2FGold)-orange?style=flat)]()
[![Model](https://img.shields.io/badge/Data%20Model-Star%20Schema-success?style=flat)]()
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

**Website:** [bishal7448.github.io/sql-data-warehouse-project/](https://bishal7448.github.io/sql-data-warehouse-project/)

An end-to-end modern data warehouse and ETL pipeline built with **Microsoft SQL Server** following the **Medallion Architecture (Bronze ➔ Silver ➔ Gold)**. This project transforms raw, unorganized extracts from disparate ERP and CRM source systems into validated, modeled, business-ready dimensions and facts structured in a **Star Schema** optimized for Business Intelligence (BI) and reporting.

---

## 📑 Table of Contents
- [📌 Project Overview](#-project-overview)
- [🏗️ High-Level Architecture](#️-high-level-architecture)
- [🔄 Source Systems & Data Integration](#-source-systems--data-integration)
- [🌊 Data Flow & Lineage](#-data-flow--data-lineage)
- [⭐ Data Mart & Dimensional Modeling](#-data-mart--dimensional-modeling)
- [📂 Project Structure](#-project-structure)
- [🚀 Execution Order & Pipeline Setup](#-execution-order--pipeline-setup)
- [🧪 Data Quality & Validation](#-data-quality--validation)
- [📖 Data Dictionary](#-data-dictionary)
- [🛠️ Tech Stack](#️-tech-stack)
- [👤 Author & Acknowledgments](#-author--acknowledgments)

---

## 📌 Project Overview

Organizations often struggle with data silos where transactional sales and customer information are split across enterprise systems (e.g., CRM and ERP) with duplicate entities, formatting inconsistencies, and invalid records. 

This project solves those challenges by implementing an enterprise-grade data warehouse pipeline featuring:
- **Idempotent Ingestion:** Raw CSV extraction into the **Bronze Layer** using efficient `BULK INSERT` batch loading.
- **Data Cleansing & Standardization:** Silver-layer transformation procedures handling nulls, trimming unwanted whitespace, standardizing gender/marital status, deduplicating customer profiles, and correcting inconsistent sales calculations.
- **Dimensional Modeling:** Gold-layer **Star Schema** with surrogate keys (`customer_key`, `product_key`) and facts (`fact_sales`) enabling high-performance slicing and dicing.
- **Quality Assurance & Testing:** Pre- and post-load SQL test suites ensuring 100% data integrity, referential consistency, and schema contract compliance.

---

## 🏗️ High-Level Architecture

The warehouse follows the industry-standard **Medallion Architecture**:

![High-Level Architecture](docs/architecture.drawio.png)

1. **Bronze Layer (Raw):** Landing zone storing raw source data as-is from CRM and ERP CSV exports with fast full load / truncation.
2. **Silver Layer (Cleaned & Conformed):** Cleansed, deduplicated, enriched, and standardized data with historical timeline normalization.
3. **Gold Layer (Business Ready):** Analytics-ready Star Schema (Dimensions & Facts) modeled via SQL Views, consumed directly by BI dashboards (Power BI / Tableau) and ad-hoc SQL reporting.

---

## 🔄 Source Systems & Data Integration

The data warehouse consolidates two main operational systems:

![Data Integration Model](docs/data_integration_model.drawio.png)

* **CRM System:** 
  - `crm_cust_info`: Customer profiles (Name, Gender, Marital Status, Create Date).
  - `crm_prd_info`: Product master data (Cost, Line, Start/End Dates).
  - `crm_sales_details`: Transactional orders (Order Number, Quantity, Price, Sales Amount).
* **ERP System:**
  - `erp_cust_az12`: Customer birthdates and gender info.
  - `erp_loc_a101`: Customer geographical data (Country codes).
  - `erp_px_cat_g1v2`: Product categories, subcategories, and maintenance flags.

---

## 🌊 Data Flow & Lineage

The end-to-end data lineage from raw CSV files through Bronze, Silver, and into Gold presentation views:

![Data Flow and Lineage](docs/data_flow.png)

---

## ⭐ Data Mart & Dimensional Modeling

The Gold layer presents a business-friendly **Star Schema** with 1 Fact table and 2 Dimension tables:

![Data Mart Star Schema](docs/data_model.png)

* **`gold.dim_customers`**: Master customer dimension blending CRM demographics with ERP geographical locations and birthdates, featuring a surrogate primary key (`customer_key`).
* **`gold.dim_products`**: Cleaned product dimension filtered for active products (`prd_end_dt IS NULL`) with standardized category and subcategory hierarchies.
* **`gold.fact_sales`**: Central fact table storing sales transactions, linking to dimensions through surrogate foreign keys (`customer_key`, `product_key`).

---

## 📂 Project Structure

```text
sql-data-warehouse-project/
├── datasets/                             # Raw CSV Source Datasets
│   ├── source_crm/                       # CRM source files (cust_info, prd_info, sales_details)
│   └── source_erp/                       # ERP source files (CUST_AZ12, LOC_A101, PX_CAT_G1V2)
├── docs/                                 # Architecture diagrams and documentation
│   ├── architecture.drawio.png           # High-Level Architecture Diagram
│   ├── data_flow.png                     # End-to-end data lineage diagram
│   ├── data_integration_model.drawio.png # Source-to-target entity relationship model
│   ├── data_model.png                    # Gold Layer Star Schema diagram
│   └── data_catalog.md                   # Comprehensive Data Dictionary for Gold Layer
├── scripts/                              # SQL Scripts (DDL & ETL Procedures)
│   ├── init_database.sql                 # Database & schema creation (DataWarehouse, schemas)
│   ├── bronze/                           # Bronze Layer scripts
│   │   ├── ddl_bronze.sql                # DDL script for raw Bronze tables
│   │   ├── proc_load_bronze.sql          # Stored procedure to bulk insert raw CSVs
│   │   └── exec_load_bronze.sql          # Execution script for Bronze load
│   ├── silver/                           # Silver Layer scripts
│   │   ├── ddl_silver.sql                # DDL script for conformed Silver tables
│   │   └── proc_load_silver.sql          # Stored procedure transforming Bronze -> Silver
│   └── gold/                             # Gold Layer scripts
│       └── ddl_gold.sql                  # DDL script creating Star Schema analytical views
├── tests/                                # Automated Quality Check Suites
│   ├── quality_checks_bronze.sql         # Quality profiling queries on raw Bronze data
│   ├── quality_checks_silver.sql         # Validation tests on cleansed Silver layer
│   └── quality_checks_gold.sql           # Referential & key integrity checks on Gold views
├── LICENSE                               # MIT License
└── README.md                             # Project documentation
```

---

## 🚀 Execution Order & Pipeline Setup

Follow these steps in **SQL Server Management Studio (SSMS)** to deploy and run the entire warehouse from scratch:

> **Before you start:** `proc_load_bronze.sql` contains file paths from the author's computer. Change each `BULK INSERT` path to the `datasets/` folder on your machine. `init_database.sql` drops an existing `DataWarehouse` database, so back it up if you have one.

### 1️⃣ Initialize Database & Schemas
Execute `scripts/init_database.sql` to drop (if exists), recreate the `DataWarehouse` database, and initialize the `bronze`, `silver`, and `gold` schemas.

### 2️⃣ Build & Load Bronze Layer (Raw Ingestion)
1. Run `scripts/bronze/ddl_bronze.sql` to create all raw tables.
2. Run `scripts/bronze/proc_load_bronze.sql` to compile the `bronze.load_bronze` stored procedure.
3. Run `scripts/bronze/exec_load_bronze.sql` (or `EXEC bronze.load_bronze;`) to load all CSV datasets into Bronze.

### 3️⃣ Build & Load Silver Layer (Cleansing & Transformation)
1. Run `scripts/silver/ddl_silver.sql` to create conformed Silver tables.
2. Run `scripts/silver/proc_load_silver.sql` to compile the `silver.load_silver` transformation procedure.
3. Execute `EXEC silver.load_silver;` to clean, normalize, deduplicate, and populate all Silver tables.

### 4️⃣ Build Gold Layer (Dimensional Views)
Run `scripts/gold/ddl_gold.sql` to generate the Star Schema views (`dim_customers`, `dim_products`, `fact_sales`).

### 5️⃣ Run Quality Assurance Tests
Execute the test suites in `tests/`:
- `tests/quality_checks_silver.sql`: Verifies zero duplicates, no unwanted spaces, valid date ranges, and calculation accuracy.
- `tests/quality_checks_gold.sql`: Validates foreign key referential integrity and surrogate key uniqueness.

---

## 🧪 Data Quality & Validation

Data quality is enforced at every layer through dedicated testing scripts:

| Test Category | Description | Target Layer |
| :--- | :--- | :--- |
| **Primary Key Uniqueness** | Ensures surrogate keys (`customer_key`, `product_key`) contain no duplicates or NULLs | Silver / Gold |
| **Referential Integrity** | Verifies all fact records link to existing dimension records without orphans | Gold |
| **String Hygiene** | Detects and removes leading/trailing whitespace (`cst_key`, names) | Silver |
| **Domain & Standardization** | Standardizes gender (`Male`/`Female`), marital status (`Married`/`Single`), and country codes | Silver |
| **Calculation Integrity** | Validates sales formulas: `Sales Amount = Quantity * Price` (handles missing/negative values) | Silver |
| **Chronological Validity** | Verifies `order_date <= shipping_date` and `start_date <= end_date` | Silver / Gold |

---

## 📖 Data Dictionary

A full field-by-field metadata catalog covering data types, business descriptions, and surrogate keys for the Gold Layer is available in **[docs/data_catalog.md](docs/data_catalog.md)**.

---

## 🛠️ Tech Stack

- **Database Engine:** Microsoft SQL Server
- **Language:** Transact-SQL (T-SQL)
- **Tooling:** SQL Server Management Studio (SSMS), Git, draw.io
- **Concepts:** Medallion Architecture, ETL / ELT, Dimensional Modeling (Star Schema), Surrogate Keys, Data Cleansing, Data Integrity Testing

---

## 👤 Author & Acknowledgments

- **Author:** [@bishal7448](https://github.com/bishal7448)
- **Project Structure:** Inspired by modern data engineering best practices and Baraa Khatib Salkini's (*Data With Baraa*) data warehouse architecture.

---

## 📄 License
This project is open-source and available under the [MIT License](LICENSE).
