# Greet by Time

A client asks for a greeting for a name and gets wording that matches the server's current time of day.

## User Story

As an API client, I want a greeting for a name that matches the time of day so that I can show a friendly message.

## Acceptance Criteria

- [ ] `GET /api/greeting?name=Ada` returns `200` with `{"greeting":"Good morning, Ada!"}` (wording depends on the time).
- [ ] Between 05:00 and 11:59 the greeting is "Good morning", between 12:00 and 17:59 "Good afternoon", otherwise "Good evening".
- [ ] A missing or blank `name` returns `400` with `{"error":"name is required"}`.
- [ ] A `name` longer than 50 characters returns `400` with `{"error":"name must be at most 50 characters"}`.

## Jira Stories

| Key | Summary | Status |
|-----|---------|--------|
| DEMO-2 | Greeting API (placeholder key) | To Do |

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/greeting?name={name}` | Greet a name according to the time of day |

## Business Rules

Each rule and edge case has an ID. Every one needs at least one scenario in `examples.md` that cites it in its `Covers:` line, unless it is marked `(open)` or `(no scenario: <reason>)`.

- **BR-01** The greeting format is `<phrase>, <name>!` where `<phrase>` is "Good morning", "Good afternoon" or "Good evening".
- **BR-02** Part of day by local time: morning 05:00-11:59, afternoon 12:00-17:59, evening 18:00-04:59.
- **BR-03** `name` is required: absent, empty or whitespace-only is invalid.
- **BR-04** `name` has at most 50 characters (multibyte-safe); 51 is invalid.
- **BR-05** Responses are JSON (`application/json`); errors use the shape `{"error":"<message>"}`.

## Testability Requirements

- Time is injectable through `Psr\Clock\ClockInterface` (`symfony/clock`); feature tests replace the `clock` service with a `MockClock` set to a fixed time.
- Feature tests call the endpoint through `KernelBrowser` and assert status code and JSON body.

## Architecture Rules Touched

`ARCH-01`, `ARCH-02`, `STD-01`, `STD-02`, `STD-03`, `SOLID-01`..`SOLID-05`, `DRY-01`, `GEN-01` (see `docs/architecture.adl.md`)

## Edge Cases

- **EC-01** (open) Time zone: "local time" means the server's default time zone. Whether the client should be able to choose a zone is **open**, out of scope for now.
- **EC-02** (open) Surrounding whitespace in `name` (e.g. `" Ada "`): **open**. Until decided, the name is used as given (only whitespace-only names are rejected).
- **EC-03** Exactly 05:00:00, 12:00:00 and 18:00:00 belong to the later part of day (boundaries are inclusive at the start).
- **EC-04** A `name` of exactly 50 characters is valid.
