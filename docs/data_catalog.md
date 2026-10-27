# Data Dictionary for Gold Layer

## Overview

The Gold Layer is the business-level data representation, structured to support analytical and reporting use cases. It consists of **dim tables** and **fact tables** for specific business metrics.

---

### 1. gold.dim_customers

- **Purpose**: Stores customer details enriched with demographic and geographic data.
- **Columns**:

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| customer_key | INT | Surrogate key uniquely identifying each customer record in the dimension table. |
| customer_id | INT | Unique numerical identifier assigned to each customer. |
| customer_number | NVARCHAR(50) | Alphanumeric identifier representing the customer, used for tracking and referencing. |
| first_name | NVARCHAR(50) | The customer's first name, as recorded in the system. |
| last_name | NVARCHAR(50) | The customer's last name or family name. |
| country | NVARCHAR(50) | The country of residence for the customer (e.g., 'Australia'). |
| marital_status | NVARCHAR(50) | The marital status of the customer (e.g., 'Married', 'Single'). |
| gender | NVARCHAR(50) | The gender of the customer (e.g., 'Male', 'Female', 'n/a'). |
| birthdate | DATE | The date of birth of the customer, formatted as YYYY-MM-DD. |
| create_date | DATE | The date when the customer record was created in the source system. |

---

### 2. gold.dim_products

- **Purpose**: Stores product details enriched with categorization and maintenance information.
- **Columns**:

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| product_key | INT | Surrogate key uniquely identifying each product record in the dimension table. |
| product_id | INT | Unique numerical identifier assigned to each product. |
| product_number | NVARCHAR(50) | Alphanumeric identifier representing the product, used for tracking and inventory. |
| product_name | NVARCHAR(50) | Descriptive name of the product. |
| category_id | NVARCHAR(50) | Unique identifier linking the product to its category. |
| category | NVARCHAR(50) | High-level classification of the product (e.g., 'Bikes', 'Accessories'). |
| sub_category | NVARCHAR(50) | Detailed sub-classification of the product within its category. |
| maintenance | NVARCHAR(50) | Maintenance requirement indicator for the product (e.g., 'Yes', 'No'). |
| product_cost | INT | Standard cost or production cost of the product. |
| product_line | NVARCHAR(50) | Product line category (e.g., 'Mountain', 'Road', 'Touring'). |
| start_date | DATE | The date when the product was introduced or became active. |

---

### 3. gold.fact_sales

- **Purpose**: Stores transactional sales details for sales analysis, connecting customer and product dimensions.
- **Columns**:

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| order_number | NVARCHAR(50) | Alphanumeric identifier representing the sales order. |
| product_key | INT | Surrogate key linking the sale to the product dimension (`gold.dim_products`). |
| customer_key | INT | Surrogate key linking the sale to the customer dimension (`gold.dim_customers`). |
| order_date | DATE | The date when the sales order was placed. |
| shipping_date | DATE | The date when the ordered items were shipped. |
| due_date | DATE | The date when the payment or delivery was due. |
| sales_amount | INT | Total monetary value of the sales transaction (Quantity * Price). |
| quantity | INT | Number of units ordered in the transaction. |
| price | INT | Unit price of the product sold. |
