# Orders — Domain Examples

Domain-level scenarios. Feature-level examples live next to each feature.

## Example 1: Customer places an order

**Given** an authenticated customer of tenant A
**When** they submit a valid order
**Then** the order is created with status `pending` and belongs to tenant A

## Example 2: Tenant isolation

**Given** orders exist for tenant A and tenant B
**When** a customer of tenant A lists orders
**Then** they see only tenant A's orders
