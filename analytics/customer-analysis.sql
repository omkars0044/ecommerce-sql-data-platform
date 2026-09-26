-- E-Commerce Order Management & Business Analytics Data Platform
-- Analytics: Customer Analysis
-- Source: verified query from database/07_joins.sql
-- Note: Customer Lifetime Value lives in sales-analysis.sql (revenue-focused metric)

-- Customers with Gmail-shaped email addresses (pattern matching / segmentation)
SELECT First_name, Email FROM Customer WHERE Email REGEXP '^[A-Za-z0-9._%+-]+@gmail\\.com$';
