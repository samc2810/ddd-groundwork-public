# Greet by Time: Examples

Each scenario becomes exactly one feature test, tagged `#[TestDox]` with its heading. Time is fixed with a `MockClock`. Requests are `GET /api/greeting`. The `Covers:` line names the business rules and edge cases from `description.md` that the scenario exercises.

## Morning greeting

Covers: BR-01, BR-02

**Given** the time is 09:00:00
**When** a client requests `/api/greeting?name=Ada`
**Then** the response is 200 with `{"greeting":"Good morning, Ada!"}`

## Afternoon greeting

Covers: BR-02

**Given** the time is 14:30:00
**When** a client requests `/api/greeting?name=Ada`
**Then** the response is 200 with `{"greeting":"Good afternoon, Ada!"}`

## Evening greeting

Covers: BR-02

**Given** the time is 20:00:00
**When** a client requests `/api/greeting?name=Ada`
**Then** the response is 200 with `{"greeting":"Good evening, Ada!"}`

## Missing name is rejected

Covers: BR-03, BR-05

**Given** any time
**When** a client requests `/api/greeting` without a name, or with a blank name
**Then** the response is 400 with `{"error":"name is required"}`

## Too long name is rejected

Covers: BR-04, BR-05

**Given** any time
**When** a client requests `/api/greeting` with a name of 51 characters
**Then** the response is 400 with `{"error":"name must be at most 50 characters"}`

## Part-of-day boundaries belong to the later part

Covers: BR-02, EC-03

**Given** the time is 04:59:59, 05:00:00, 11:59:59, 12:00:00, 17:59:59 or 18:00:00
**When** a client requests `/api/greeting?name=Ada`
**Then** the greeting starts with "Good evening", "Good morning", "Good morning", "Good afternoon", "Good afternoon" and "Good evening" respectively

## A name of exactly 50 characters is accepted

Covers: EC-04

**Given** the time is 09:00:00
**When** a client requests `/api/greeting` with a name of 50 characters
**Then** the response is 200 and the greeting contains the name
