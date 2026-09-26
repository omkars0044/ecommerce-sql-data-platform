# E-Commerce Order Management & Business Analytics Data Platform

A portfolio-grade relational database project combining a transactional (OLTP) order management system with an analytical (OLAP) star schema for business reporting.

## Business Problem

Built around three real user stories:

- **Customer:** wants to place and track orders so purchase status is clear.
- **Warehouse staff:** wants to view/update inventory so stock stays accurate and out-of-stock situations are caught early.
- **Sales manager:** wants sales analysis by product, category, and time period to understand business performance.

## Architecture

The platform is split into two layers:

- **OLTP layer** — normalized transactional schema handling orders, inventory, and customers in real time.
- **OLAP layer** — a Star Schema (`dim_date`, `dim_product`, `dim_customer`, `dim_warehouse`, `fact_sales`) built for fast, denormalized business reporting.

See `docs/architecture.md` for full architecture documentation and `docs/er-diagram.md` for the entity-relationship diagram.

## Database Schema

**Engine:** MySQL 8.0.46

### OLTP Tables
- `Category` (self-referencing hierarchy)
- `Warehouse`
- `Customer`
- `Product`
- `Inventory` (resolves Product <-> Warehouse many-to-many)
- `Order`
- `Order_Items` (resolves Order <-> Product many-to-many)
- `Inventory_Log` (audit table)

### OLAP Star Schema
- `dim_date`, `dim_product`, `dim_customer`, `dim_warehouse`
- `fact_sales` — grain: one product, within one order, sold on one date, attributed to one warehouse

Full column-level detail is in `docs/data-dictionary.md`. Normalization/BCNF analysis is in `docs/normalization.md`.

## SQL Concepts Demonstrated

- DDL, DML, constraints (PK/FK, unique, check constraints)
- Joins across multiple tables
- Subqueries (including correlated subqueries)
- Common Table Expressions (CTE), including a recursive CTE for category hierarchy traversal
- Window functions (`RANK()`, `RANK() OVER (PARTITION BY ...)`)
- Views (`vw_low_stock_alert`)
- Stored procedures (`sp_place_order`)
- Triggers (`trg_inventory_update`)
- Events (`ev_cleanup_old_inventory_logs`)
- Indexing and query optimization (`EXPLAIN`, `SHOW INDEX`)
- Pattern matching (`LIKE`, `REGEXP`)
- DCL / access control (scoped `warehouse_staff` database user)
- Normalization review up to BCNF

## Analytics

Verified business analytics queries are organized under `analytics/`:

- `sales-analysis.sql` — revenue by category, customer lifetime value, monthly revenue trend
- `customer-analysis.sql` — customer segmentation via pattern matching
- `product-analysis.sql` — top-selling products overall and per category, product name pattern matching
- `inventory-analysis.sql` — low-stock alerts, inventory urgency ranking

## Project Structure

```text
ecommerce-sql-data-platform/
├── database/          # DDL, DML, constraints, and all SQL implementation files (01-16)
├── analytics/          # Business-facing analytics queries
├── docs/               # Requirements, architecture, normalization, data dictionary, ER diagram, use cases
├── diagrams/
├── screenshots/
└── README.md
```

## How to Run

1. Ensure MySQL 8.x is installed and running.
2. In MySQL Workbench, run the scripts in `database/` in numeric order (01 through 16) to build the schema, load sample data, and create all database objects.
3. Run the queries in `analytics/` to reproduce the verified business analytics results.

## Key Design Decisions

- **Star Schema over Snowflake Schema** for the OLAP layer — sufficient for this project's scale and reporting needs without unnecessary complexity. See `docs/architecture.md` for the full rationale.
- **Correlated subquery for warehouse attribution** in `fact_sales`, since `Order_Items` does not store the fulfilling warehouse (see Known Limitations).

## Known Limitations

- **Warehouse attribution in `fact_sales` is approximate, not exact fulfillment data.** The OLTP schema does not record which warehouse fulfilled a given order line, so a deterministic correlated subquery attributes a stocking warehouse per product. This should not be interpreted as verified fulfillment history.

## Future Improvements

- Snowflake Schema normalization of the OLAP dimensions, if reporting requirements grow more complex.
- Storing actual fulfillment warehouse at order time to remove the current attribution approximation.
- Expanding `dim_date` and fact data beyond the current single-month sample dataset.
