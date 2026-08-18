# Data Model

## Source relationship model

```mermaid
erDiagram
    CUSTOMERS ||--|| ORDERS : places
    ORDERS ||--o{ ORDER_ITEMS : contains
    PRODUCTS ||--o{ ORDER_ITEMS : identifies
    SELLERS ||--o{ ORDER_ITEMS : fulfills
    CATEGORY_TRANSLATION ||--o{ PRODUCTS : translates

    CUSTOMERS {
        string customer_id PK
        string customer_unique_id
        string customer_state
    }
    ORDERS {
        string order_id PK
        string customer_id FK
        string order_status
        timestamp purchase_timestamp
        timestamp delivered_customer_date
        timestamp estimated_delivery_date
    }
    ORDER_ITEMS {
        string order_id PK,FK
        int order_item_id PK
        string product_id FK
        string seller_id FK
        decimal price
        decimal freight_value
    }
    PRODUCTS {
        string product_id PK
        string product_category_name FK
    }
    SELLERS {
        string seller_id PK
        string seller_state
    }
    CATEGORY_TRANSLATION {
        string product_category_name PK
        string product_category_name_english
    }
```

Important grain note: `orders` has one row per order, while `order_items` has one row per order line. KPI calculations must not join the two tables without aggregating the item table first, or order-level metrics will be duplicated.

## Power BI semantic model

```mermaid
flowchart TD
    D["Date dimension"] --> O["Order fulfillment fact"]
    D --> C["Order-category fact"]
    D --> S["Seller-order fact"]
    R["Customer state dimension"] --> O
    R --> C
    R --> S
```

All relationships are one-to-many with single-direction filtering. The three fact views remain disconnected from one another.

