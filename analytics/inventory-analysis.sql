-- E-Commerce Order Management & Business Analytics Data Platform
-- Analytics: Inventory Analysis
-- Source: verified queries from database/07_joins.sql

-- Low stock alert (products at or below reorder level)
SELECT
    p.Product_name,
    w.Warehouse_name,
    i.Stock_quantity,
    i.Reorder_level
FROM Inventory i
JOIN Product p ON i.Product_ID = p.Product_ID
JOIN Warehouse w ON i.Warehouse_ID = w.Warehouse_ID
WHERE i.Stock_quantity <= i.Reorder_level;

-- Inventory urgency ranking (RANK by stock buffer, most urgent first)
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
