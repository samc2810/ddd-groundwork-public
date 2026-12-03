# Data: Example Domain (Orders)

Fictional example. Logical data model of the domain. Notation: Mermaid `erDiagram`, logical level only (see `constraints.md`, "Data model notation"). Replace with the entities your domain owns.

## Ownership

This domain owns `ORDER` and `ORDER_LINE`. `TENANT` and `PRODUCT` are owned by other domains and are drawn only as boundary references; this domain reads them through their public interface (ADL `DOM-02`) and never writes them. Payment and shipping data live in the Payments and Shipping domains.

## Model

```mermaid
erDiagram
    TENANT ||--o{ ORDER : owns
    ORDER ||--|{ ORDER_LINE : contains
    PRODUCT ||--o{ ORDER_LINE : "is ordered as"
    ORDER {
        string id PK
        string tenant_id FK "boundary reference"
        string status "pending, confirmed, cancelled"
        datetime placed_at "when the order was placed"
    }
    ORDER_LINE {
        string id PK
        string order_id FK
        string product_id FK "boundary reference"
        int quantity "at least 1"
    }
    TENANT {
        string id PK "owned by another domain"
    }
    PRODUCT {
        string id PK "owned by another domain"
    }
```

## Field meaning and invariants

- **Order status** moves only `pending → confirmed` or `pending → cancelled`. A `confirmed` order cannot be cancelled and a cancelled order never changes again (see [Order cancellation](_example-feature/description.md), "Business Rules").
- An order has at least one line. Quantity is at least 1.
- Every order belongs to exactly one tenant, resolved from the authenticated credential (ADL `ARCH-05`).
- Prices and payment state are not part of this model; they belong to Payments.

## Physical schema

Migrations and models in the codebase are the source of truth for column types, indexes and constraints. When they change, update this file in the same change (ADL `DATA-02`).
