-- E-Commerce Order Management & Business Analytics Data Platform
-- Analytics: Sales & Revenue Analysis
-- Source: verified queries from database/06_queries.sql

-- Revenue by category
SELECT
    dp.Category_name,
    SUM(fs.Total_revenue) AS Total_revenue,
    COUNT(*) AS Line_items_sold
FROM fact_sales fs
JOIN dim_product dp ON fs.Product_key = dp.Product_key
GROUP BY dp.Category_name
ORDER BY Total_revenue DESC;

-- Customer Lifetime Value
SELECT
    dc.First_name,
    dc.Last_name,
    SUM(fs.Total_revenue) AS Lifetime_value,
    COUNT(DISTINCT fs.Order_ID) AS Total_orders
FROM fact_sales fs
JOIN dim_customer dc ON fs.Customer_key = dc.Customer_key
GROUP BY dc.First_name, dc.Last_name
ORDER BY Lifetime_value DESC;

-- Monthly revenue trend
SELECT
    dd.Year,
    dd.Month,
    SUM(fs.Total_revenue) AS Monthly_revenue,
    COUNT(*) AS Line_items_sold
FROM fact_sales fs
JOIN dim_date dd ON fs.Date_ID = dd.Date_ID
GROUP BY dd.Year, dd.Month
ORDER BY dd.Year, dd.Month;
