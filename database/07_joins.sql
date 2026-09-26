-- E-Commerce Order Management & Business Analytics Data Platform
-- JOIN-based Queries

-- Low stock alert view logic (Inventory + Product + Warehouse)
-- Underlying logic for vw_low_stock_alert (see 11_views.sql)
SELECT
    p.Product_name,
    w.Warehouse_name,
    i.Stock_quantity,
    i.Reorder_level
FROM Inventory i
JOIN Product p ON i.Product_ID = p.Product_ID
JOIN Warehouse w ON i.Warehouse_ID = w.Warehouse_ID
WHERE i.Stock_quantity <= i.Reorder_level;

-- Inventory urgency ranking (JOIN across 3 tables + computed column)
SELECT
    p.Product_name,
    w.Warehouse_name,
    i.Stock_quantity,
    i.Reorder_level,
    (i.Stock_quantity - i.Reorder_level) AS Stock_buffer,
    RANK() OVER (ORDER BY (i.Stock_quantity - i.Reorder_level) ASC) AS Urgency_rank
FROM Inventory i
JOIN Product p ON i.Product_ID = p.Product_ID
JOIN Warehouse w ON i.Warehouse_ID = w.Warehouse_ID
ORDER BY Urgency_rank;

-- Pattern matching: products with "Wireless" in the name
SELECT Product_name FROM Product WHERE Product_name LIKE '%Wireless%';

-- Pattern matching: customers with Gmail-shaped email addresses
SELECT First_name, Email FROM Customer WHERE Email REGEXP '^[A-Za-z0-9._%+-]+@gmail\\.com$';