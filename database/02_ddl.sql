-- E-Commerce Order Management & Business Analytics Data Platform
-- DDL: Table Definitions (OLTP Layer)

CREATE TABLE `category` (
  `Category_ID` int NOT NULL AUTO_INCREMENT,
  `Category_name` varchar(100) NOT NULL,
  `Description` text,
  `Parent_Category_ID` int DEFAULT NULL,
  PRIMARY KEY (`Category_ID`),
  KEY `fk_category_parent` (`Parent_Category_ID`),
  CONSTRAINT `fk_category_parent` FOREIGN KEY (`Parent_Category_ID`) REFERENCES `category` (`Category_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `warehouse` (
  `Warehouse_ID` int NOT NULL AUTO_INCREMENT,
  `Warehouse_name` varchar(100) NOT NULL,
  `Location` varchar(255) NOT NULL,
  `Status` enum('Active','Inactive') NOT NULL DEFAULT 'Active',
  PRIMARY KEY (`Warehouse_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `customer` (
  `Customer_ID` int NOT NULL AUTO_INCREMENT,
  `First_name` varchar(50) NOT NULL,
  `Last_name` varchar(50) NOT NULL,
  `Email` varchar(100) NOT NULL,
  `Phone_number` varchar(20) NOT NULL,
  `Registration_date` date NOT NULL DEFAULT (curdate()),
  `Account_status` enum('Active','Inactive') NOT NULL DEFAULT 'Active',
  PRIMARY KEY (`Customer_ID`),
  UNIQUE KEY `Email` (`Email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `product` (
  `Product_ID` int NOT NULL AUTO_INCREMENT,
  `Product_name` varchar(150) NOT NULL,
  `SKU` varchar(50) NOT NULL,
  `Description` text,
  `Brand` varchar(100) DEFAULT NULL,
  `Price` decimal(10,2) NOT NULL,
  `Category_ID` int DEFAULT NULL,
  `Status` enum('Active','Inactive') NOT NULL DEFAULT 'Active',
  `Created_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `Last_updated_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`Product_ID`),
  UNIQUE KEY `SKU` (`SKU`),
  KEY `Category_ID` (`Category_ID`),
  CONSTRAINT `product_ibfk_1` FOREIGN KEY (`Category_ID`) REFERENCES `category` (`Category_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `inventory` (
  `Inventory_ID` int NOT NULL AUTO_INCREMENT,
  `Product_ID` int NOT NULL,
  `Warehouse_ID` int NOT NULL,
  `Stock_quantity` int NOT NULL DEFAULT '0',
  `Reorder_level` int NOT NULL DEFAULT '0',
  `Last_updated_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`Inventory_ID`),
  UNIQUE KEY `unique_product_warehouse` (`Product_ID`,`Warehouse_ID`),
  KEY `Warehouse_ID` (`Warehouse_ID`),
  CONSTRAINT `inventory_ibfk_1` FOREIGN KEY (`Product_ID`) REFERENCES `product` (`Product_ID`),
  CONSTRAINT `inventory_ibfk_2` FOREIGN KEY (`Warehouse_ID`) REFERENCES `warehouse` (`Warehouse_ID`),
  CONSTRAINT `chk_reorder_nonnegative` CHECK ((`Reorder_level` >= 0)),
  CONSTRAINT `chk_stock_nonnegative` CHECK ((`Stock_quantity` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `order` (
  `Order_ID` int NOT NULL AUTO_INCREMENT,
  `Customer_ID` int NOT NULL,
  `Order_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `Order_status` enum('Placed','Shipped','Delivered','Cancelled') NOT NULL DEFAULT 'Placed',
  `Shipping_address` varchar(255) NOT NULL,
  `Total_amount` decimal(10,2) NOT NULL,
  PRIMARY KEY (`Order_ID`),
  KEY `Customer_ID` (`Customer_ID`),
  KEY `idx_order_status` (`Order_status`),
  CONSTRAINT `order_ibfk_1` FOREIGN KEY (`Customer_ID`) REFERENCES `customer` (`Customer_ID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE `order_items` (
  `Order_Items_ID` int NOT NULL AUTO_INCREMENT,
  `Order_ID` int NOT NULL,
  `Product_ID` int NOT NULL,
  `Quantity` int NOT NULL,
  `Price_at_order_time` decimal(10,2) NOT NULL,
  PRIMARY KEY (`Order_Items_ID`),
  UNIQUE KEY `unique_order_product` (`Order_ID`,`Product_ID`),
  KEY `Product_ID` (`Product_ID`),
  CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`Order_ID`) REFERENCES `order` (`Order_ID`),
  CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`Product_ID`) REFERENCES `product` (`Product_ID`),
  CONSTRAINT `chk_quantity_positive` CHECK ((`Quantity` > 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;