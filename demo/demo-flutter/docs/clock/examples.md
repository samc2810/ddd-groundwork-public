# Clock: Domain Examples

Domain-level scenarios. Feature-level examples live next to each feature.

## Example 1: Reading the time

**Given** it is 03:00:00 local time
**When** a user looks at the app
**Then** the hour hand points at 3, and the minute and second hands point at 12

## Example 2: Time moves on

**Given** the clock is showing a time
**When** one second passes
**Then** the clock shows the time one second later
