# Entity relationship diagrams

The diagrams reflect table names and foreign-key relationships in the SQL scripts. `Inventory_Log` is populated by the inventory trigger but does not declare an explicit foreign key to `Inventory`.

## OLTP schema

```mermaid
erDiagram
    CUSTOMER ||--o{ ORDER : places
    ORDER ||--o{ ORDER_ITEMS : contains
    PRODUCT ||--o{ ORDER_ITEMS : appears_in
    CATEGORY ||--o{ PRODUCT : contains
    CATEGORY ||--o{ CATEGORY : parent_of
    PRODUCT ||--o{ INVENTORY : stocked_as
    WAREHOUSE ||--o{ INVENTORY : holds
    INVENTORY ||--o{ INVENTORY_LOG : quantity_changes

    CUSTOMER {
        INT Customer_ID PK
        VARCHAR Email UK
        DATE Registration_date
        ENUM Account_status
    }
    ORDER {
        INT Order_ID PK
        INT Customer_ID FK
        DATETIME Order_date
        ENUM Order_status
        DECIMAL Total_amount
    }
    ORDER_ITEMS {
        INT Order_Items_ID PK
        INT Order_ID FK
        INT Product_ID FK
        INT Quantity
        DECIMAL Price_at_order_time
    }
    PRODUCT {
        INT Product_ID PK
        VARCHAR SKU UK
        VARCHAR Product_name
        DECIMAL Price
        INT Category_ID FK
    }
    CATEGORY {
        INT Category_ID PK
        VARCHAR Category_name
        INT Parent_Category_ID FK
    }
    INVENTORY {
        INT Inventory_ID PK
        INT Product_ID FK
        INT Warehouse_ID FK
        INT Stock_quantity
        INT Reorder_level
    }
    WAREHOUSE {
        INT Warehouse_ID PK
        VARCHAR Warehouse_name
        VARCHAR Location
    }
    INVENTORY_LOG {
        INT Log_ID PK
        INT Inventory_ID
        INT Old_quantity
        INT New_quantity
        DATETIME Changed_at
    }
```

`Inventory` resolves the Product–Warehouse many-to-many relationship. `Order_Items` resolves the Order–Product relationship. The trigger writes inventory changes to the audit table; the SQL does not enforce that relationship with a declared foreign key.

## OLAP sales star schema

```mermaid
erDiagram
    DIM_DATE ||--o{ FACT_SALES : dates
    DIM_PRODUCT ||--o{ FACT_SALES : describes
    DIM_CUSTOMER ||--o{ FACT_SALES : buys
    DIM_WAREHOUSE ||--o{ FACT_SALES : attributed_to

    DIM_DATE {
        INT Date_ID PK
        DATE Full_date
        INT Year
        INT Month
        INT Day
    }
    DIM_PRODUCT {
        INT Product_key PK
        INT Product_ID
        VARCHAR Product_name
        VARCHAR SKU
        VARCHAR Category_name
    }
    DIM_CUSTOMER {
        INT Customer_key PK
        INT Customer_ID
        VARCHAR Email
        VARCHAR Account_status
    }
    DIM_WAREHOUSE {
        INT Warehouse_key PK
        INT Warehouse_ID
        VARCHAR Warehouse_name
        VARCHAR Location
    }
    FACT_SALES {
        INT Sale_ID PK
        INT Date_ID FK
        INT Product_key FK
        INT Customer_key FK
        INT Warehouse_key FK
        INT Order_ID
        INT Quantity
        DECIMAL Unit_price
        DECIMAL Total_revenue
    }
```

The `fact_sales` grain is one product line per order and date with one attributed warehouse. Warehouse attribution is approximate because `Order_Items` does not identify the warehouse that fulfilled a line. `Order_ID` is retained for traceability but is not an OLTP foreign key.
