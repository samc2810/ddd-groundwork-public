# Greet Language: Examples

Each scenario becomes exactly one feature test, tagged `#[TestDox]` with its heading. Time is fixed with a `MockClock`. The `Covers:` line names the business rules and edge cases from `description.md` that the scenario exercises.

## German morning greeting

Covers: BR-02

**Given** the time is 09:00:00
**When** a client requests `/api/greeting?name=Ada&lang=de`
**Then** the response is 200 with `{"greeting":"Guten Morgen, Ada!"}`

## German afternoon greeting

Covers: BR-02

**Given** the time is 14:30:00
**When** a client requests `/api/greeting?name=Ada&lang=de`
**Then** the response is 200 with `{"greeting":"Guten Tag, Ada!"}`

## German evening greeting

Covers: BR-02

**Given** the time is 20:00:00
**When** a client requests `/api/greeting?name=Ada&lang=de`
**Then** the response is 200 with `{"greeting":"Guten Abend, Ada!"}`

## Language defaults to English

Covers: BR-01

**Given** the time is 09:00:00
**When** a client requests `/api/greeting?name=Ada` without `lang`
**Then** the response is 200 with `{"greeting":"Good morning, Ada!"}`

## Language is case-insensitive

Covers: BR-04

**Given** the time is 09:00:00
**When** a client requests `/api/greeting?name=Ada&lang=DE`
**Then** the response is 200 with `{"greeting":"Guten Morgen, Ada!"}`

## Unsupported language is rejected

Covers: BR-01

**Given** any time
**When** a client requests `/api/greeting?name=Ada&lang=fr`
**Then** the response is 400 with `{"error":"lang must be one of: en, de"}`

## Regional language variant is rejected

Covers: EC-02

**Given** any time
**When** a client requests `/api/greeting?name=Ada&lang=de-AT`
**Then** the response is 400 with `{"error":"lang must be one of: en, de"}`

## Name error is reported before the language error

Covers: BR-05, EC-03

**Given** any time
**When** a client requests `/api/greeting?name=&lang=fr`
**Then** the response is 400 with `{"error":"name is required"}`
