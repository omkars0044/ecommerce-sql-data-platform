# Entity Relationship Diagram

## E-Commerce Order Management & Business Analytics Data Platform

The following ER diagram represents the OLTP schema and its relationships.

```mermaid
erDiagram

    CUSTOMER ||--o{ ORDER : places
    CATEGORY ||--o{ PRODUCT : contains
    CATEGORY ||--o{ CATEGORY : "parent of"
    PRODUCT ||--o{ INVENTORY : stocked_as
    WAREHOUSE ||--o{ INVENTORY : holds
    ORDER ||--o{ ORDER_ITEMS : contains
    PRODUCT ||--o{ ORDER_ITEMS : appears_in

    CUSTOMER {
        INT Customer_ID PK
        VARCHAR First_name
        VARCHAR Last_name
        VARCHAR Email
        VARCHAR Phone_number
        DATE Registration_date
        ENUM Account_status
    }

    CATEGORY {
        INT Category_ID PK
        VARCHAR Category_name
        TEXT Description
        INT Parent_Category_ID FK
    }

    PRODUCT {
        INT Product_ID PK
        VARCHAR Product_name
        VARCHAR SKU
        TEXT Description
        VARCHAR Brand
        DECIMAL Price
        INT Category_ID FK
        ENUM Status
        DATETIME Created_date
        DATETIME Last_updated_date
    }

    WAREHOUSE {
        INT Warehouse_ID PK
        VARCHAR Warehouse_name
        VARCHAR Location
        ENUM Status
    }

    INVENTORY {
        INT Inventory_ID PK
        INT Product_ID FK
        INT Warehouse_ID FK
        INT Stock_quantity
        INT Reorder_level
        DATETIME Last_updated_date
    }

    ORDER {
        INT Order_ID PK
        INT Customer_ID FK
        DATETIME Order_date
        ENUM Order_status
        VARCHAR Shipping_address
        DECIMAL Total_amount
    }

    ORDER_ITEMS {
        INT Order_Items_ID PK
        INT Order_ID FK
        INT Product_ID FK
        INT Quantity
        DECIMAL Price_at_order_time
    }
`` 
## Relationship Summary

- One customer can place many orders.
- One category can contain many products.
- A category can have many child categories through the self-referencing Parent_Category_ID.
- One product can have inventory records across multiple warehouses.
- One warehouse can contain inventory records for multiple products.
- One order can contain many order items.
- One product can appear in many order items.

`Inventory` resolves the many-to-many relationship between Product and Warehouse.

`Order_Items` resolves the many-to-many relationship between Order and Product.

The OLTP schema is normalized through 3NF, while the Category self-reference supports the project's hierarchical category structure.



