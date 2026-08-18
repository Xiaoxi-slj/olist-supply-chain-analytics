# Data Model

## Source tables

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

`orders` contains one row per order, while `order_items` contains one row per order line. Item-level values are aggregated before they are joined to the order table; otherwise, orders with multiple items would be counted more than once in order-level KPIs.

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

The model uses two shared dimensions and three analytical fact views:

- `vw_order_fulfillment`: one row per order
- `vw_category_delivery`: one row per order-category combination
- `vw_seller_fulfillment`: one row per seller-order combination
- `vw_dim_date`: shared purchase-date dimension
- `vw_dim_customer_state`: shared customer-state dimension

All relationships are one-to-many with single-direction filtering from dimensions to facts. The fact views are not connected to one another. This design preserves each analytical grain and avoids ambiguous filter paths.

## Model assumptions

- Purchase date is the common time key across all three fact views.
- Customer state is used as the shared geographic dimension.
- Product category and seller ID remain fact-specific attributes because they do not apply to every analytical view.
- Order-level KPIs are calculated only from `vw_order_fulfillment`.

