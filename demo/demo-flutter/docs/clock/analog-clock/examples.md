# Analog Clock: Examples

Each scenario becomes exactly one feature test, named after its heading. Time is fixed with a fake `Now` function. Angles are in degrees, clockwise from 12 o'clock, with a tolerance of 0.1°, and are read from the hands' semantics (see the feature description). The `Covers:` line names the business rules and edge cases from `description.md`, or the ADL rules, that the scenario exercises.

## Three o'clock

Covers: BR-03

**Given** the time is 03:00:00
**When** the app is shown
**Then** the hour hand is at 90°, the minute hand at 0° and the second hand at 0°

## Noon and midnight look the same

Covers: BR-04, EC-01

**Given** the time is 12:00:00
**When** the app is shown
**Then** all three hands are at 0°

**Given** the time is 00:00:00
**When** the app is shown
**Then** all three hands are at 0°

## A time between the marks

Covers: BR-01, BR-02, BR-03

**Given** the time is 10:10:30
**When** the app is shown
**Then** the hour hand is at 305.25°, the minute hand at 63° and the second hand at 180°

## The second hand ticks

Covers: BR-01, BR-06

**Given** the time is 03:00:00 and the app is shown
**When** one second passes
**Then** the second hand is at 6° and the minute hand is at 0.1°

## The clock keeps ticking

Covers: BR-06

**Given** the time is 03:00:00 and the app is shown
**When** three seconds pass, one after another
**Then** the second hand is at 18°

## Rollover at the end of a minute

Covers: EC-02

**Given** the time is 03:00:59 and the app is shown
**When** one second passes
**Then** the second hand is at 0° and the minute hand is at 6°

## Afternoon uses the 12-hour dial

Covers: BR-04

**Given** the time is 15:00:00
**When** the app is shown
**Then** the hour hand is at 90°

## Resuming after a pause

Covers: EC-04

**Given** the app is shown at 03:00:00 and then sent to the background
**When** the time becomes 03:05:00 and the app is resumed
**Then** the minute hand is at 30° immediately, without showing the old time

## No leaked timers

Covers: ARCH-04

**Given** the app is shown
**When** the clock screen is closed
**Then** no further updates are scheduled (rule `ARCH-04`)

## The time is announced to screen readers

Covers: BR-07

**Given** the time is 15:04:09
**When** the app is shown
**Then** the clock is labelled "Current time 15:04:09" for assistive technology
