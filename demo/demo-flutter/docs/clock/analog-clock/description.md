# Analog Clock

A small analogue clock that shows the current local time and keeps running.

## User Story

As a user, I want to see an analogue clock with the current time so that I can tell the time at a glance.

## Acceptance Criteria

- [ ] The app shows a round clock face with 12 hour marks and three hands: hour, minute, second.
- [ ] The hands show the device's current local time.
- [ ] The clock updates once per second (the second hand ticks; it does not sweep).
- [ ] The clock keeps correct time after the app has been in the background and resumes.

## Jira Stories

| Key | Summary | Status |
|-----|---------|--------|
| DEMO-1 | Analog clock | To Do |

## Business Rules

Each rule and edge case has an ID. Every one needs at least one scenario in `examples.md` that cites it in its `Covers:` line, unless it is marked `(open)` or `(no scenario: <reason>)`.

Angles are measured clockwise from 12 o'clock, in degrees.

- **BR-01** Second hand = `seconds * 6`.
- **BR-02** Minute hand = `(minutes + seconds / 60) * 6`.
- **BR-03** Hour hand = `((hours % 12) + minutes / 60 + seconds / 3600) * 30`.
- **BR-04** The dial is 12-hour: 00:00:00 and 12:00:00 look identical.
- **BR-05** (no scenario: tests inject the time, so the device clock is not reachable from a feature test; see ADL `ARCH-01`) The time is the device's local time.
- **BR-06** The clock updates once per second, for as long as it is shown (the second hand ticks; it does not sweep).
- **BR-07** The clock as a whole is labelled `Current time HH:mm:ss` (local time, 24-hour) for assistive technology.

## Testability Requirements

Feature tests are the only tests, so the UI must expose what they need to check:

- Each hand exposes its angle through `Semantics`: identifiers `hand-hour`, `hand-minute`, `hand-second`, with the angle in degrees as the value (up to two decimals, e.g. `305.25`). Feature tests read these and compare with a 0.1° tolerance.
- The clock's label for assistive technology (`BR-07`) is a `Semantics` label, which feature tests read as well.
- Time is injectable through a `Now` function so tests can fix and advance it (see ADL `ARCH-01`).
- `Semantics.identifier` is available in Flutter 3.38.5 (verified). On older versions, fall back to a `ValueKey` per hand plus `Semantics.value`.

## Architecture Rules Touched

`ARCH-01`, `ARCH-02`, `ARCH-03`, `ARCH-04`, `ARCH-05` (see `docs/architecture.adl.md`)

## Edge Cases

- **EC-01** Midnight and noon: all three hands point at 12.
- **EC-02** Moments around the 59 -> 00 second rollover: the second hand returns to 12 and the minute hand advances.
- **EC-03** (no scenario: no special handling exists, so there is nothing to observe) Daylight-saving changes: the clock follows the device's local time; no special handling.
- **EC-04** App resumed after a long pause: shows the current time immediately, not the stale time.
