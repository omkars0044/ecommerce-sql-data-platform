# E-commerce SQL Data Platform

A MySQL 8 project with a normalized order-management schema (OLTP), a separate sales star schema (OLAP), and SQL examples for operational workflows and business reporting.

## Problem

Order entry and inventory updates need relational integrity, while managers need queries that aggregate revenue and sales across customers, products, warehouses, and dates. The project keeps those workloads in separate schemas so their design goals are explicit.

## Implemented components

- **OLTP:** Category, Warehouse, Customer, Product, Inventory, Order, Order_Items, and Inventory_Log tables.
- **OLAP:** `dim_date`, `dim_product`, `dim_customer`, `dim_warehouse`, and `fact_sales`.
- **Database objects:** constraints, a low-stock view, an order-placement stored procedure, an inventory audit trigger, and a scheduled cleanup event.
- **Analytics:** example sales, customer, product, and inventory queries.
- **Learning examples:** DDL/DML, joins, subqueries, CTEs, window functions, views, procedures, functions, triggers, events, and access control.

## Architecture

```mermaid
flowchart LR
    subgraph OLTP["OLTP: normalized operational schema"]
        C[Customer] --> O[Order]
        O --> I[Order_Items]
        P[Product] --> I
        CAT[Category] --> P
        P --> INV[Inventory]
        W[Warehouse] --> INV
        INV -. quantity changes .-> LOG[Inventory_Log]
    end
    OLTP -->|sample transformation scripts| DW
    subgraph DW["OLAP: sales star schema"]
        F[fact_sales]
        D[dim_date] --> F
        DP[dim_product] --> F
        DC[dim_customer] --> F
        DWarehouse[dim_warehouse] --> F
    end
    F --> A[Analytics queries]
```

The OLTP ER diagram and the schema details are in [`docs/er-diagram.md`](docs/er-diagram.md), [`docs/architecture.md`](docs/architecture.md), and [`docs/data-dictionary.md`](docs/data-dictionary.md).

## OLTP and OLAP design decisions

- OLTP tables separate customers, orders, products, categories, and inventory to support keys, constraints, and transactional updates.
- `Inventory` and `Order_Items` represent many-to-many relationships. `Inventory_Log` records quantity changes through a trigger.
- OLAP uses a star schema: `fact_sales` stores line-level measures and foreign keys to four dimensions; product category is flattened into `dim_product` for simpler reporting.
- Fact grain is one product line within an order, on a date, attributed to a warehouse. **Warehouse attribution is approximate:** order lines do not record the fulfilling warehouse, so the load script chooses a stocking warehouse. It is not fulfillment history.
- The fact table keeps `Order_ID` for traceability but does not declare it as a foreign key to the OLTP schema.

## Requirements and setup

- MySQL 8.x (the scripts use MySQL-specific syntax, including `ENUM`, stored programs, triggers, and events).
- A MySQL client with permission to create a database and its objects. The access-control example also needs privileges to create and grant a database user.

Create the schema and sample data in a disposable development database by running `database/01_database_setup.sql` and then scripts `02` through `16` in numeric order. Some scripts change the active database user or create scheduled events; inspect them before running against a shared server. Then run the desired queries under `analytics/`.

The warehouse script includes sample rows and a date-dimension generator example. These scripts demonstrate a project schema; they do not implement a continuously running ETL service.

## Directory structure

```text
.
├── database/     # Numbered setup, schema, sample data and SQL feature examples
├── analytics/    # Business-oriented reporting queries
└── docs/         # Requirements, architecture, ER diagram, dictionary and use cases
```

## Error handling and security

- Run scripts in a disposable database first. Review DDL, grants, stored routines, triggers, and scheduled events for your MySQL version and environment.
- Sample customer details are fictional examples. Replace them before adapting the schema for a real deployment.
- The sample access-control scripts are educational and do not constitute a complete production security model.
- The stored procedure has no explicit exception handler/rollback block. Add and test transaction failure handling before using a similar routine for real orders.

## Testing and evaluation

No automated integration test suite is included. Validation should use a fresh MySQL 8 instance: execute the scripts in order, inspect table constraints and database objects, and run representative queries from `analytics/`. Check event scheduler and user-grant permissions separately.

## Limitations and future work

- No application layer, migration framework, repeatable ETL process, or continuous integration database test is included.
- Sample warehouse attribution is approximate, and the sample dataset is small.
- Add explicit rollback/error handling, actual order-line fulfillment warehouse data, and an idempotent ETL process with quality checks.

## License

No license file is present. All rights are reserved unless the repository owner adds a license.
