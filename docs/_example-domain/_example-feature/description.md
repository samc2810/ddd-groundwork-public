# Order Cancellation

A customer can cancel an order while it is still `pending`.

## User Story

As a customer, I want to cancel a pending order so that I am not charged for something I no longer want.

## Acceptance Criteria

- [ ] A `pending` order can be cancelled by its owner.
- [ ] A `confirmed` order cannot be cancelled.
- [ ] Cancelling an order of another tenant is impossible (appears as not found).

## Jira Stories

| Key | Summary | Status |
|-----|---------|--------|
| PROJ-XXX | Cancel order endpoint | To Do |
| PROJ-XXX | Acceptance tests for cancellation | To Do |

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/v1/orders/{id}/cancel` | Cancel a pending order |

## Business Rules

Each rule and edge case has an ID. Every one needs at least one scenario in `examples.md` that cites it in its `Covers:` line, unless it is marked `(open)` or `(no scenario: <reason>)`.

- **BR-01** Only `pending` orders can be cancelled.
- **BR-02** (no scenario: there is no way to reverse a cancellation, so there is nothing to observe) Cancellation is final.
- **BR-03** An order of another tenant appears as not found.

## Architecture Rules Touched

`ARCH-01`, `ARCH-04`, `ARCH-05` (see `docs/architecture.adl.md`)

## Edge Cases

- **EC-01** (open) Order already cancelled → idempotent success or conflict? (decide and record here)
- **EC-02** Order confirmed between page load and click → clear error message.
