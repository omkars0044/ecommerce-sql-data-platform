-- E-Commerce Order Management & Business Analytics Data Platform
-- Sample Data (OLTP Layer)

INSERT INTO `category` (Category_ID, Category_name, Description, Parent_Category_ID) VALUES
(1, 'Electronics', 'Electronic devices and accessories', NULL),
(2, 'Apparel', 'Clothing and fashion items', NULL),
(3, 'Home & Kitchen', 'Household and kitchen products', NULL),
(4, 'Mobile Accessories', 'Accessories for mobile devices', 1),
(5, 'Audio Devices', 'Headphones, speakers, and audio equipment', 1),
(6, 'Formal Wear', 'Formal clothing items', 2);

INSERT INTO `warehouse` (Warehouse_ID, Warehouse_name, Location, Status) VALUES
(1, 'Mumbai Central Warehouse', 'Mumbai, Maharashtra', 'Active'),
(2, 'Pune Distribution Hub', 'Pune, Maharashtra', 'Active');

INSERT INTO `customer` (Customer_ID, First_name, Last_name, Email, Phone_number, Registration_date, Account_status) VALUES
(1, 'Rahul', 'Sharma', 'rahul.sharma@example.com', '+91-9876543210', '2026-09-22', 'Active'),
(2, 'Priya', 'Patel', 'priya.patel@example.com', '+91-9123456780', '2026-09-22', 'Active'),
(3, 'Aman', 'Verma', 'aman.verma@example.com', '+91-9988776655', '2026-09-22', 'Active');

INSERT INTO `product` (Product_ID, Product_name, SKU, Description, Brand, Price, Category_ID, Status, Created_date, Last_updated_date) VALUES
(1, 'Wireless Mouse', 'ELEC-WM-001', 'Ergonomic wireless mouse with USB receiver', 'TechGrip', 799.00, 1, 'Active', '2026-09-22 11:37:33', '2026-09-22 11:37:33'),
(2, 'Bluetooth Headphones', 'ELEC-BH-002', 'Over-ear wireless headphones with noise cancellation', 'SoundWave', 2499.00, 1, 'Active', '2026-09-22 11:37:33', '2026-09-22 11:37:33'),
(3, 'Cotton T-Shirt', 'APRL-TS-001', 'Round-neck cotton t-shirt, unisex', 'UrbanThread', 499.00, 2, 'Active', '2026-09-22 11:37:33', '2026-09-22 11:37:33'),
(4, 'Non-Stick Frying Pan', 'HOME-FP-001', '28cm non-stick frying pan with induction base', 'CookWell', 899.00, 3, 'Active', '2026-09-22 11:37:33', '2026-09-22 11:37:33');

INSERT INTO `inventory` (Inventory_ID, Product_ID, Warehouse_ID, Stock_quantity, Reorder_level, Last_updated_date) VALUES
(1, 1, 1, 49, 10, '2026-09-22 11:58:49'),
(2, 2, 1, 29, 5, '2026-09-22 12:01:56'),
(3, 3, 2, 98, 20, '2026-09-22 11:53:43'),
(4, 4, 1, 25, 5, '2026-09-22 11:39:18'),
(5, 2, 2, 3, 5, '2026-09-22 11:43:15');

INSERT INTO `order` (Order_ID, Customer_ID, Order_date, Order_status, Shipping_address, Total_amount) VALUES
(1, 1, '2026-09-22 11:39:29', 'Placed', 'Flat 302, Whitefield Residency, Mumbai', 3298.00),
(2, 2, '2026-09-22 11:39:29', 'Placed', 'B-14, Green Park Society, Pune', 499.00),
(3, 3, '2026-09-22 11:53:47', 'Placed', 'C-22, Lake View Apartments, Mumbai', 998.00),
(4, 2, '2026-09-22 11:58:49', 'Placed', 'B-14, Green Park Society, Pune', 799.00),
(5, 3, '2026-09-22 12:01:56', 'Placed', 'C-22, Lake View Apartments, Mumbai', 2499.00);

INSERT INTO `order_items` (Order_Items_ID, Order_ID, Product_ID, Quantity, Price_at_order_time) VALUES
(1, 1, 1, 1, 799.00),
(2, 1, 2, 1, 2499.00),
(3, 2, 3, 1, 499.00),
(4, 3, 3, 2, 499.00),
(5, 4, 1, 1, 799.00),
(6, 5, 2, 1, 2499.00);