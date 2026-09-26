# Business Use Cases

This document describes the real business use cases supported by the E-Commerce Order Management & Business Analytics Data Platform, mapped to the underlying database objects that implement them.

## 1. Customer Order Management
**Actor:** Customer
**Use Case:** Place a new order and have inventory automatically updated.
**Implementation:** `sp_place_order` stored procedure; `Order`, `Order_Items` tables; `trg_inventory_update` trigger.

## 2. Order Tracking
**Actor:** Customer
**Use Case:** View the status of a placed order.
**Implementation:** `Order.Order_status` column; queries in `06_queries.sql`.

## 3. Inventory Monitoring
**Actor:** Warehouse staff
**Use Case:** View current stock levels per product per warehouse.
**Implementation:** `Inventory` table; `Inventory_Log` audit table.

## 4. Low-Stock Alerting
**Actor:** Warehouse staff
**Use Case:** Identify products at or below reorder level before they run out.
**Implementation:** `vw_low_stock_alert` view.

## 5. Inventory Urgency Ranking
**Actor:** Warehouse staff
**Use Case:** Rank low-stock items by urgency (how far below reorder level) to prioritize restocking.
**Implementation:** Window functions (`RANK() OVER (PARTITION BY ...)`) in `10_window_functions.sql`.

## 6. Sales / Revenue Analysis
**Actor:** Sales manager
**Use Case:** Analyze total revenue over a given period (e.g. monthly).
**Implementation:** `fact_sales`, `dim_date`; aggregate queries in `06_queries.sql` and OLAP layer.

## 7. Category Performance
**Actor:** Sales manager
**Use Case:** Compare revenue and item counts across product categories, including hierarchical categories.
**Implementation:** Recursive CTE over `Category` (`09_cte.sql`); `dim_product`, `fact_sales`.

## 8. Customer Lifetime Value
**Actor:** Sales manager
**Use Case:** Identify highest-value customers by total historical spend.
**Implementation:** Aggregate queries joining `Customer`, `Order`, `Order_Items`; `dim_customer`, `fact_sales`.

## 9. Product Performance
**Actor:** Sales manager
**Use Case:** Identify best- and worst-performing products by revenue and quantity sold.
**Implementation:** `fact_sales`, `dim_product`; join-based queries in `07_joins.sql`.

## 10. Warehouse Analysis
**Actor:** Sales manager / Warehouse staff
**Use Case:** Approximate which warehouse fulfilled which sales, for regional performance insight.
**Implementation:** `dim_warehouse`, `fact_sales`; correlated subquery warehouse attribution logic.
**Known Limitation:** `Order_Items` does not store the actual fulfillment warehouse, so this attribution is approximate, not exact fulfillment data.

## 11. Management Reporting
**Actor:** Sales manager
**Use Case:** Combine OLAP star schema data for period-over-period business reporting.
**Implementation:** Star schema (`dim_date`, `dim_product`, `dim_customer`, `dim_warehouse`, `fact_sales`) in `16_data_warehouse.sql`.
