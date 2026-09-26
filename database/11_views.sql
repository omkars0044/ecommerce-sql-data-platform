-- E-Commerce Order Management & Business Analytics Data Platform
-- Views

-- Low stock alert view: flags inventory at or below reorder level
CREATE VIEW vw_low_stock_alert AS
SELECT
    p.Product_name,
    w.Warehouse_name,
    i.Stock_quantity,
    i.Reorder_level
FROM Inventory i
JOIN Product p ON i.Product_ID = p.Product_ID
JOIN Warehouse w ON i.Warehouse_ID = w.Warehouse_ID
WHERE i.Stock_quantity <= i.Reorder_level;