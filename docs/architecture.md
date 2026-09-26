# Architecture

## High-Level Data Flow

    OLTP
     |
    ETL / ELT
     |
    Data Warehouse
     |
    OLAP
     |
    Business Analytics

## Layer 1: OLTP (Online Transaction Processing)

A normalized relational schema (ecommerce_data_platform) handling live,
transactional business operations - placing orders, updating inventory,
registering customers. Optimized for write consistency and data integrity,
not analytical read speed.

7 tables: Category, Warehouse, Customer, Product, Inventory, Order,
Order_Items. See docs/data-dictionary.md for full column-level detail and
docs/normalization.md for the normalization reasoning behind this design.

Supporting objects:
- vw_low_stock_alert (view) - surfaces understocked inventory.
- sp_place_order (stored procedure) - atomically places an order,
  deducts stock, and records the order/order items in a single
  transaction.
- trg_inventory_update (trigger) - audits every stock quantity change
  into Inventory_Log.
- ev_cleanup_old_inventory_logs (event) - scheduled daily cleanup of
  audit logs older than 90 days.

## ETL / ELT: OLTP -> Data Warehouse

Data is extracted from the OLTP tables, transformed (denormalized where
appropriate for analytical convenience - see docs/normalization.md's
"Deliberate Denormalization" section), and loaded into the OLAP star
schema. Order_Items does not record which warehouse fulfilled a specific
order, so warehouse attribution in fact_sales uses a correlated subquery
to deterministically pick one stocking warehouse per product (documented
in database/08_subqueries.sql) - a known, accepted approximation rather
than a true fulfillment record.

## Layer 2: OLAP / Data Warehouse (Star Schema)

A denormalized Star Schema optimized for fast analytical reads rather
than transactional writes.

Grain of fact_sales: one row = one product, within one order, sold on
one date, from one (attributed) warehouse.

- fact_sales (fact table) - Quantity, Unit_price, Total_revenue,
  FKs to all 4 dimensions below, plus Order_ID kept as a plain
  traceability column (deliberately not an FK, since data warehouses
  are conventionally kept structurally independent from live OLTP).
- dim_date - full calendar year, populated programmatically.
- dim_product - denormalized (flattened Category_name), with Product_ID
  kept as a traceability column back to OLTP.
- dim_customer - Account_status stored as plain VARCHAR (not ENUM) since
  OLTP already enforces that constraint at the source.
- dim_warehouse - straightforward, no denormalization needed.

## Layer 3: Business Analytics

SQL queries against the star schema answer the three original user
stories directly - see docs/business-use-cases.md and analytics/ for
the actual queries (revenue by category/product/customer/time, top
sellers, inventory urgency ranking).

## Security Layer (DCL)

A restricted MySQL user (warehouse_staff) demonstrates least-privilege
access control: SELECT+UPDATE on Inventory, SELECT-only on Product and
Warehouse, and no access at all to Customer or Order - verified with a
real access-denied test, not just a grant listing.

## Why This Architecture

Separating OLTP and OLAP avoids a common real-world problem: a schema
optimized for transactional integrity (many small, normalized tables)
is poorly suited for analytical queries (which favor fewer, wider,
denormalized tables). Keeping them separate lets each layer be optimized
for what it actually needs to do.
