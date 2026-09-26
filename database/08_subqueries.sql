-- E-Commerce Order Management & Business Analytics Data Platform
-- Subqueries

-- Correlated subquery: deterministically pick ONE warehouse per product
-- when populating fact_sales.
--
-- Background: Order_Items does not record which warehouse fulfilled an
-- order. A plain JOIN through Inventory matched each product to every
-- warehouse it exists in, producing duplicate fact_sales rows (8 instead
-- of 6) when a product (e.g. Bluetooth Headphones) is stocked in more
-- than one warehouse. This correlated subquery picks a single,
-- deterministic warehouse per product instead.
--
-- This is a known, accepted approximation: warehouse attribution in
-- fact_sales reflects "a" stocking warehouse for the product, not the
-- warehouse that actually fulfilled that specific order.

SELECT
    oi.Order_ID,
    oi.Product_ID,
    (
        SELECT i.Warehouse_ID
        FROM Inventory i
        WHERE i.Product_ID = oi.Product_ID
        ORDER BY i.Warehouse_ID
        LIMIT 1
    ) AS Attributed_warehouse_id
FROM Order_Items oi;