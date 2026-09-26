# Business Requirements

## Project

E-Commerce Order Management & Business Analytics Data Platform

## User Stories

The entire schema and feature set was driven by three user stories,
established before any table was designed:

1. As a customer, I want to place and track orders, so I know if my
   purchase was processed and when it will arrive.
2. As a warehouse staff member, I want to view/update inventory, so I
   can maintain accurate stock and avoid selling out-of-stock products.
3. As a sales manager, I want to analyze sales by product/category/time
   period, so I can understand performance.

## Functional Requirements Derived From the User Stories

### Customer / Order Management
- Customers can be registered and identified uniquely (Customer table).
- Orders must record who placed them, when, their current status, and
  the shipping address (Order table).
- An order's total amount must reflect what was actually charged at the
  time of purchase, independent of later price changes (Order.Total_amount
  stored, not calculated live).
- An order can contain multiple products, each with its own quantity and
  the price at the time of purchase (Order_Items, with Price_at_order_time
  as a deliberate price snapshot).

### Inventory / Warehouse Management
- Products must be trackable across multiple warehouses, with independent
  stock levels per warehouse (Inventory junction table, Product<->Warehouse
  M:N).
- Each product/warehouse combination must have a reorder threshold, so
  understocking can be detected (Inventory.Reorder_level, and
  vw_low_stock_alert view).
- Stock changes must be auditable (Inventory_Log table, populated via
  trg_inventory_update trigger).
- Old audit log data should not accumulate indefinitely
  (ev_cleanup_old_inventory_logs event, 90-day retention).

### Sales Analytics
- The business must be able to analyze revenue by category, by product,
  by customer, and by time period (fact_sales / dim_product / dim_customer
  / dim_date, and the analytics queries built on them).
- The business must be able to identify its best-selling products overall
  and within each category (RANK() / PARTITION BY window function queries).
- The business must be able to identify high-value customers (Customer
  Lifetime Value query).

## Non-Functional Requirements
- Data integrity must be enforced at the database level (PK/FK/UNIQUE/CHECK
  constraints), not left to application code alone.
- Concurrent order placement must not corrupt stock levels (transactions,
  sp_place_order procedure, atomicity).
- Sensitive customer data must not be readable by roles that do not need
  it (DCL: warehouse_staff user, scoped GRANTs).
- Frequently filtered/joined columns should be indexed for performance
  (verified via EXPLAIN, e.g. idx_order_status).
