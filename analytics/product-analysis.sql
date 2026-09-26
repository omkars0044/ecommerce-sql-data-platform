-- E-Commerce Order Management & Business Analytics Data Platform
-- Analytics: Product Analysis
-- Source: verified queries from database/10_window_functions.sql and database/07_joins.sql

-- Top-selling product overall (RANK, no partition)
SELECT
    dp.Product_name,
    SUM(fs.Total_revenue) AS Total_revenue,
    RANK() OVER (ORDER BY SUM(fs.Total_revenue) DESC) AS Revenue_rank
FROM fact_sales fs
JOIN dim_product dp ON fs.Product_key = dp.Product_key
GROUP BY dp.Product_name
ORDER BY Revenue_rank;

-- Top-selling product PER CATEGORY (RANK + PARTITION BY)
SELECT
    dp.Category_name,
    dp.Product_name,
    SUM(fs.Total_revenue) AS Total_revenue,
    RANK() OVER (PARTITION BY dp.Category_name ORDER BY SUM(fs.Total_revenue) DESC) AS Rank_in_category
FROM fact_sales fs
JOIN dim_product dp ON fs.Product_key = dp.Product_key
GROUP BY dp.Category_name, dp.Product_name
ORDER BY dp.Category_name, Rank_in_category;

-- Products with "Wireless" in the name (pattern matching)
SELECT Product_name FROM Product WHERE Product_name LIKE '%Wireless%';
