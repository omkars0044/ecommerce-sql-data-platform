# Data Dictionary

## OLTP Tables

### Category

| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| Category_ID | INT | PK, AUTO_INCREMENT | Unique identifier for each category |
| Category_name | VARCHAR(100) | NOT NULL | Name of the category |
| Description | TEXT | — | Description of the category |
| Parent_Category_ID | INT | FK, NULL | References Category_ID for subcategory hierarchy |

### Warehouse

| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| Warehouse_ID | INT | PK, AUTO_INCREMENT | Unique identifier for each warehouse |
| Warehouse_name | VARCHAR(100) | — | Name of the warehouse |
| Location | VARCHAR(255) | — | Warehouse location/address |
| Status | ENUM('Active','Inactive') | DEFAULT 'Active' | Current warehouse status |

### Customer

| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| Customer_ID | INT | PK, AUTO_INCREMENT | Unique identifier for each customer |
| First_name | VARCHAR(50) | — | Customer first name |
| Last_name | VARCHAR(50) | — | Customer last name |
| Email | VARCHAR(100) | UNIQUE | Customer email address |
| Phone_number | VARCHAR(20) | — | Customer phone number |
| Registration_date | DATE | DEFAULT CURRENT_DATE | Date customer registered |
| Account_status | ENUM('Active','Inactive') | DEFAULT 'Active' | Customer account status |

### Product

| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| Product_ID | INT | PK, AUTO_INCREMENT | Unique identifier for each product |
| Product_name | VARCHAR(150) | — | Product name |
| SKU | VARCHAR(50) | UNIQUE | Business identifier for the product |
| Description | TEXT | — | Product description |
| Brand | VARCHAR(100) | — | Product brand |
| Price | DECIMAL(10,2) | — | Current product price |
| Category_ID | INT | FK | References Category |
| Status | ENUM | — | Product status |
| Created_date | DATETIME | — | Product creation timestamp |
| Last_updated_date | DATETIME | ON UPDATE CURRENT_TIMESTAMP | Last modification timestamp |

### Inventory

| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| Inventory_ID | INT | PK, AUTO_INCREMENT | Unique inventory record |
| Product_ID | INT | FK | References Product |
| Warehouse_ID | INT | FK | References Warehouse |
| Stock_quantity | INT | CHECK >= 0 | Current quantity in stock |
| Reorder_level | INT | CHECK >= 0 | Stock threshold for replenishment |
| Last_updated_date | DATETIME | AUTO UPDATE | Last inventory update |

### Order

| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| Order_ID | INT | PK, AUTO_INCREMENT | Unique identifier for each order |
| Customer_ID | INT | FK, NOT NULL | References Customer |
| Order_date | DATETIME | DEFAULT CURRENT_TIMESTAMP | Date and time order was placed |
| Order_status | ENUM('Placed','Shipped','Delivered','Cancelled') | DEFAULT 'Placed' | Current order status |
| Shipping_address | VARCHAR(255) | — | Address used for shipping |
| Total_amount | DECIMAL(10,2) | — | Historical total amount of the order |

### Order_Items

| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| Order_Items_ID | INT | PK, AUTO_INCREMENT | Unique identifier for each order item |
| Order_ID | INT | FK | References Order |
| Product_ID | INT | FK | References Product |
| Quantity | INT | CHECK > 0 | Quantity ordered |
| Price_at_order_time | DECIMAL(10,2) | — | Product price captured when ordered |

### Inventory_Log

| Column | Data Type | Key / Constraint | Description |
|---|---|---|---|
| Log_ID | INT | PK, AUTO_INCREMENT | Unique identifier for each inventory log |
| Inventory_ID | INT | — | Inventory record whose quantity changed |
| Old_quantity | INT | — | Quantity before update |
| New_quantity | INT | — | Quantity after update |
| Changed_at | DATETIME | — | Time of inventory change |

## OLAP / Data Warehouse Tables

### dim_date

| Column | Data Type | Description |
|---|---|---|
| Date_ID | INT | Date key in YYYYMMDD format |
| Full_date | DATE | Calendar date |
| Year | INT | Calendar year |
| Month | INT | Month number |
| Month_name | VARCHAR | Month name |
| Quarter | INT | Calendar quarter |
| Day | INT | Day of month |
| Day_of_week | VARCHAR(15) | Calendar day name |

### dim_product

| Column | Data Type | Description |
|---|---|---|
| Product_key | INT | Surrogate warehouse key |
| Product_ID | INT | OLTP product identifier |
| Product_name | VARCHAR | Product name |
| SKU | VARCHAR | Product SKU |
| Brand | VARCHAR | Product brand |
| Category_name | VARCHAR | Flattened category name |
| Price | DECIMAL(10,2) | Current product price |

### dim_customer

| Column | Data Type | Description |
|---|---|---|
| Customer_key | INT | Surrogate warehouse key |
| Customer_ID | INT | OLTP customer identifier |
| First_name | VARCHAR | Customer first name |
| Last_name | VARCHAR | Customer last name |
| Email | VARCHAR | Customer email |
| Registration_date | DATE | Date customer registered |
| Account_status | VARCHAR | Customer account status |

### dim_warehouse

| Column | Data Type | Description |
|---|---|---|
| Warehouse_key | INT | Surrogate warehouse key |
| Warehouse_ID | INT | OLTP warehouse identifier |
| Warehouse_name | VARCHAR | Warehouse name |
| Location | VARCHAR | Warehouse location |

### fact_sales

**Grain:** One row represents one product within one order, sold on one date, from one attributed warehouse.

| Column | Data Type | Description |
|---|---|---|
| Sale_ID | INT | Surrogate fact key |
| Date_ID | INT | References dim_date |
| Product_key | INT | References dim_product |
| Customer_key | INT | References dim_customer |
| Warehouse_key | INT | References dim_warehouse |
| Order_ID | INT | OLTP order identifier for traceability |
| Quantity | INT | Quantity sold |
| Unit_price | DECIMAL(10,2) | Price per unit at order time |
| Total_revenue | DECIMAL(10,2) | Revenue for the line item |
