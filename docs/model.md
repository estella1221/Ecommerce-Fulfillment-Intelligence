# Relational and dimensional model

The diagram shows key columns. The [DDL](../sql/01_schema.sql) preserves source column names, including Olist's spelling of `lenght`, for PostgreSQL header checks.

```mermaid
erDiagram
  customers ||--o{ orders : places
  orders ||--o{ order_items : contains
  sellers ||--o{ order_items : fulfills
  products ||--o{ order_items : describes
  orders ||--o{ payments : receives
  orders ||--o{ reviews : receives
  customers {
    text customer_id PK
    text customer_unique_id
    char customer_state
  }
  orders {
    text order_id PK
    text customer_id FK
    timestamp order_purchase_timestamp
  }
  order_items {
    text order_id PK,FK
    int order_item_id PK
    text seller_id FK
    text product_id FK
  }
  products {
    text product_id PK
    text product_category_name
  }
  sellers {
    text seller_id PK
  }
  payments {
    text order_id PK,FK
    int payment_sequential PK
    numeric payment_value
  }
  reviews {
    text order_id PK,FK
    text review_id PK
    int review_score
  }
```

## Analytical layer

```mermaid
erDiagram
  dim_month ||--o{ order_fact : groups
  customers ||--o{ order_fact : identifies
  order_fact ||--o{ seller_order_fact : involves
  sellers ||--o{ seller_order_fact : supplies
  order_fact ||--o{ category_order_fact : spans
  products ||--o{ order_items : classifies
  order_fact ||--o{ order_items : details
```

| Relation | One row per | Intended use |
| --- | --- | --- |
| order_fact | Order | Payment, item value, freight, rating, delivery time and late flag |
| dim_month | Observed purchase month | Calendar year and quarter |
| customers | Customer record | Destination state and cross-order buyer ID |
| order_items | Order and line number | Product and seller dimensions, line price and freight |
| seller_order_fact | Seller and order | Exposure across distinct orders per seller |
| category_order_fact | Category and order | Exposure per category, including unknown |

[The views](../sql/02_views.sql) aggregate payments, items and reviews independently before joining. Joining two items directly to three payments would produce six rows and double the payment total. Left joins preserve orders with no matching child. Seller and category totals can overlap across groups. Their views omit monetary measures.

The materialized order fact is rebuilt in the same transaction as the source tables. After manual source edits, rebuild the project from its CSVs to restore consistency. The loader stages typed rows, converts empty fields to NULL, collapses exact repeats and rejects conflicting keys. All seven files retained every row in the [verified run](results/quality.txt). Review IDs can span orders, so the key includes both identifiers.
