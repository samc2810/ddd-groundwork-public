# Greet Language

A client can choose whether the greeting is in English or German.

## User Story

As an API client, I want to choose the greeting language so that I can greet German and English speakers.

## Acceptance Criteria

- [ ] `GET /api/greeting?name=Ada&lang=de` returns the greeting in German, e.g. `{"greeting":"Guten Morgen, Ada!"}`.
- [ ] Without `lang`, the greeting is in English.
- [ ] `lang` is case-insensitive: `DE` and `de` behave the same.
- [ ] Any other `lang` value returns `400` with `{"error":"lang must be one of: en, de"}`.

## Jira Stories

| Key | Summary | Status |
|-----|---------|--------|
| DEMO-3 | Greeting language (placeholder key) | To Do |

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/greeting?name={name}&lang={en\|de}` | Same endpoint as [Greet by time](../greet-by-time/description.md), with an optional `lang` |

## Business Rules

Each rule and edge case has an ID. Every one needs at least one scenario in `examples.md` that cites it in its `Covers:` line, unless it is marked `(open)` or `(no scenario: <reason>)`.

- **BR-01** Supported languages: `en` (default), `de`.
- **BR-02** German phrases: morning "Guten Morgen", afternoon "Guten Tag", evening "Guten Abend". Format is `<phrase>, <name>!`.
- **BR-03** (no scenario: the boundaries are tested once, in Greet by time) Part-of-day boundaries are the same as in [Greet by time](../greet-by-time/description.md).
- **BR-04** `lang` is matched case-insensitively. An empty `lang` (`lang=`) is an unsupported value.
- **BR-05** Name validation rules from Greet by time still apply and are checked first.

## Testability Requirements

Same as [Greet by time](../greet-by-time/description.md): injectable clock, `KernelBrowser` feature tests.

## Architecture Rules Touched

`ARCH-01`, `ARCH-02`, `STD-01`, `STD-02`, `STD-03`, `SOLID-01`..`SOLID-05`, `DRY-01`, `GEN-01` (see `docs/architecture.adl.md`)

## Edge Cases

- **EC-01** (open) `lang=` (empty): treated as unsupported (`400`), not as "default". Open for review: should empty fall back to `en`?
- **EC-02** Regional variants such as `de-AT` or `en-GB` are unsupported and return `400`.
- **EC-03** Both `name` and `lang` invalid: the `name` error is reported (`BR-05`).
