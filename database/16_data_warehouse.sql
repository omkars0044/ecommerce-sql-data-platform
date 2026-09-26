-- E-Commerce Order Management & Business Analytics Data Platform
-- OLAP Layer: Star Schema (Dimensions + Fact Table)

-- ==========================================================
-- DIMENSION: dim_date
-- ==========================================================
CREATE TABLE `dim_date` (
  `Date_ID` int NOT NULL,
  `Full_date` date NOT NULL,
  `Day` int NOT NULL,
  `Month` int NOT NULL,
  `Month_name` varchar(20) NOT NULL,
  `Quarter` int NOT NULL,
  `Year` int NOT NULL,
  `Day_of_week` varchar(15) NOT NULL,
  PRIMARY KEY (`Date_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- dim_date is populated programmatically (365 rows, full year 2026)
-- using a recursive CTE date generator, e.g.:
--
-- INSERT INTO dim_date (Date_ID, Full_date, Day, Month, Month_name, Quarter, Year, Day_of_week)
-- WITH RECURSIVE date_series AS (
--     SELECT DATE('2026-01-01') AS dt
--     UNION ALL
--     SELECT dt + INTERVAL 1 DAY FROM date_series WHERE dt < '2026-12-31'
-- )
-- SELECT
--     CAST(DATE_FORMAT(dt, '%Y%m%d') AS UNSIGNED),
--     dt,
--     DAY(dt),
--     MONTH(dt),
--     MONTHNAME(dt),
--     QUARTER(dt),
--     YEAR(dt),
--     DAYNAME(dt)
-- FROM date_series;

-- ==========================================================
-- DIMENSION: dim_product
-- ==========================================================
CREATE TABLE `dim_product` (
  `Product_key` int NOT NULL AUTO_INCREMENT,
  `Product_ID` int NOT NULL,
  `Product_name` varchar(150) NOT NULL,
  `SKU` varchar(50) NOT NULL,
  `Brand` varchar(100) DEFAULT NULL,
  `Category_name` varchar(100) DEFAULT NULL,
  `Price` decimal(10,2) NOT NULL,
  PRIMARY KEY (`Product_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `dim_product` (Product_key, Product_ID, Product_name, SKU, Brand, Category_name, Price) VALUES
(1, 1, 'Wireless Mouse', 'ELEC-WM-001', 'TechGrip', 'Electronics', 799.00),
(2, 2, 'Bluetooth Headphones', 'ELEC-BH-002', 'SoundWave', 'Electronics', 2499.00),
(3, 3, 'Cotton T-Shirt', 'APRL-TS-001', 'UrbanThread', 'Apparel', 499.00),
(4, 4, 'Non-Stick Frying Pan', 'HOME-FP-001', 'CookWell', 'Home & Kitchen', 899.00);

-- ==========================================================
-- DIMENSION: dim_customer
-- ==========================================================
CREATE TABLE `dim_customer` (
  `Customer_key` int NOT NULL AUTO_INCREMENT,
  `Customer_ID` int NOT NULL,
  `First_name` varchar(50) NOT NULL,
  `Last_name` varchar(50) NOT NULL,
  `Email` varchar(100) NOT NULL,
  `Registration_date` date NOT NULL,
  `Account_status` varchar(20) NOT NULL,
  PRIMARY KEY (`Customer_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `dim_customer` (Customer_key, Customer_ID, First_name, Last_name, Email, Registration_date, Account_status) VALUES
(1, 1, 'Rahul', 'Sharma', 'rahul.sharma@example.com', '2026-09-22', 'Active'),
(2, 2, 'Priya', 'Patel', 'priya.patel@example.com', '2026-09-22', 'Active'),
(3, 3, 'Aman', 'Verma', 'aman.verma@example.com', '2026-09-22', 'Active');

-- ==========================================================
-- DIMENSION: dim_warehouse
-- ==========================================================
CREATE TABLE `dim_warehouse` (
  `Warehouse_key` int NOT NULL AUTO_INCREMENT,
  `Warehouse_ID` int NOT NULL,
  `Warehouse_name` varchar(100) NOT NULL,
  `Location` varchar(255) NOT NULL,
  PRIMARY KEY (`Warehouse_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `dim_warehouse` (Warehouse_key, Warehouse_ID, Warehouse_name, Location) VALUES
(1, 1, 'Mumbai Central Warehouse', 'Mumbai, Maharashtra'),
(2, 2, 'Pune Distribution Hub', 'Pune, Maharashtra');

-- ==========================================================
-- FACT TABLE: fact_sales
-- Grain: one row = one product, within one order, sold on one date,
-- from one (attributed) warehouse.
-- ==========================================================
CREATE TABLE `fact_sales` (
  `Sale_ID` int NOT NULL AUTO_INCREMENT,
  `Date_ID` int NOT NULL,
  `Product_key` int NOT NULL,
  `Customer_key` int NOT NULL,
  `Warehouse_key` int NOT NULL,
  `Order_ID` int NOT NULL,
  `Quantity` int NOT NULL,
  `Unit_price` decimal(10,2) NOT NULL,
  `Total_revenue` decimal(10,2) NOT NULL,
  PRIMARY KEY (`Sale_ID`),
  KEY `Date_ID` (`Date_ID`),
  KEY `Product_key` (`Product_key`),
  KEY `Customer_key` (`Customer_key`),
  KEY `Warehouse_key` (`Warehouse_key`),
  CONSTRAINT `fact_sales_ibfk_1` FOREIGN KEY (`Date_ID`) REFERENCES `dim_date` (`Date_ID`),
  CONSTRAINT `fact_sales_ibfk_2` FOREIGN KEY (`Product_key`) REFERENCES `dim_product` (`Product_key`),
  CONSTRAINT `fact_sales_ibfk_3` FOREIGN KEY (`Customer_key`) REFERENCES `dim_customer` (`Customer_key`),
  CONSTRAINT `fact_sales_ibfk_4` FOREIGN KEY (`Warehouse_key`) REFERENCES `dim_warehouse` (`Warehouse_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

INSERT INTO `fact_sales` (Sale_ID, Date_ID, Product_key, Customer_key, Warehouse_key, Order_ID, Quantity, Unit_price, Total_revenue) VALUES
(1, 20260922, 1, 2, 1, 4, 1, 799.00, 799.00),
(2, 20260922, 1, 1, 1, 1, 1, 799.00, 799.00),
(3, 20260922, 2, 3, 1, 5, 1, 2499.00, 2499.00),
(4, 20260922, 2, 1, 1, 1, 1, 2499.00, 2499.00),
(5, 20260922, 3, 3, 2, 3, 2, 499.00, 998.00),
(6, 20260922, 3, 2, 2, 2, 1, 499.00, 499.00);