# Order Cancellation — Examples

Concrete scenarios. Each one becomes exactly one acceptance test, named after its heading. The `Covers:` line names the business rules and edge cases from `description.md` (or ADL rules) that the scenario exercises.

## Cancel a pending order

Covers: BR-01

**Given** an authenticated customer with a `pending` order
**When** they `POST /api/v1/orders/{id}/cancel`
**Then** they receive 200 and the order status is `cancelled`

## Cannot cancel a confirmed order

Covers: BR-01, EC-02

**Given** an authenticated customer with a `confirmed` order
**When** they `POST /api/v1/orders/{id}/cancel`
**Then** they receive 409 and the order status is unchanged

## Another tenant's order

Covers: BR-03, ARCH-05

**Given** an order that belongs to tenant B
**When** a customer of tenant A cancels it
**Then** they receive 404
