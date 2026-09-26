# Normalization

## Overview

The OLTP schema was designed and verified against 1NF, 2NF, and 3NF. Design
decisions were reasoned through directly rather than applied as rules -
including diagnosing an intentionally bad (unnormalized) table before
arriving at the final schema.

## 1NF - Atomic Values, No Repeating Groups

All columns hold a single, atomic value per row. No table stores comma-
separated or repeating data in a single column (e.g., a customer's orders
are not stored as a list inside the Customer row - they live in a separate
Order table, one row per order).

## 2NF - No Partial Dependency

Applies specifically to tables with composite keys. Order_Items was
deliberately given a surrogate primary key (Order_Items_ID) rather than a
composite key of (Order_ID, Product_ID), which sidesteps partial-dependency
risk directly. The composite pair is still enforced as a UNIQUE constraint
(unique_order_product), preserving the business rule (one line item per
product per order) without exposing the table to partial-dependency issues
on a composite PK.

## 3NF - No Transitive Dependency

Non-key columns depend only on the primary key, not on other non-key
columns. For example, Product.Category_ID is a foreign key to Category
rather than storing Category_name directly on Product - this avoids a
transitive dependency (Product_ID -> Category_ID -> Category_name) and the
update anomaly it would cause if a category were renamed.

## BCNF Check

BCNF requires that for every functional dependency X -> Y, X must be a
candidate key. All tables in this schema were reviewed for the classic BCNF
violation pattern (multiple overlapping candidate keys with cross-
determinacy between them, e.g. the Student/Course/Instructor textbook case).
No table in this schema exhibits that pattern - every determinant found is
a genuine candidate key of its table. The schema is in BCNF.

## Deliberate Denormalization (and why)

Not everything is fully normalized - a few deliberate exceptions exist,
each with a stated reason:

- Order.Total_amount is stored, not calculated live from Order_Items. This
  is a deliberate historical-fact snapshot: an order's total should reflect
  what was charged at the time, not recalculate if prices or line items
  change later.
- Order_Items.Price_at_order_time is a price snapshot, not a live foreign
  key to Product.Price. Product prices change over time; an order's
  line-item price must not silently change with them.
- fact_sales.Total_revenue (OLAP layer) is stored rather than computed
  live, for the same historical-fact reasoning, and because OLAP fact
  tables are conventionally optimized for read performance over storage
  efficiency.
- dim_product.Category_name (OLAP layer) is denormalized/flattened from
  the OLTP Category table. This is standard data-warehouse practice:
  dimension tables favor query simplicity for BI tools over strict
  normalization, since the OLTP layer already enforces the normalized
  source of truth.

## Functional / Partial / Transitive Dependency - Practical Notes

- Functional dependency: Product_ID -> Product_name, Price, ... - every
  non-key attribute in Product is fully determined by Product_ID.
- Partial dependency: avoided in Order_Items via the surrogate key design
  described above.
- Transitive dependency: avoided via foreign keys (e.g. Category_ID)
  instead of duplicating derived attributes across tables.
