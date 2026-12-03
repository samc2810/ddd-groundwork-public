# Data: Clock

Logical data model of the Clock domain. Notation: Mermaid `erDiagram`, logical level only (see `constraints.md`, "Data model notation").

## Ownership

The Clock domain **persists nothing**. It owns two short-lived, in-memory concepts. Both are derived from the device clock on every tick; neither is stored or sent anywhere. This file exists to show the structure in a demo that has no database; a real domain would list its persisted entities here.

## Model

```mermaid
erDiagram
    LOCAL_TIME ||--|| HAND_ANGLES : "determines"
    LOCAL_TIME {
        int hour "0-23"
        int minute "0-59"
        int second "0-59"
    }
    HAND_ANGLES {
        double hour "degrees clockwise from 12"
        double minute "degrees clockwise from 12"
        double second "degrees clockwise from 12"
    }
```

## Field meaning and invariants

- **Local time**: the device's wall-clock time, supplied through the injected `Now` function (ADL `ARCH-01`).
- **Hand angles**: computed from local time only (ADL `ARCH-03`); formulas are in [`analog-clock/description.md`](analog-clock/description.md), "Business Rules".
- Every angle is in `[0, 360)`. The 12-hour dial maps 00:00 and 12:00 to the same hour angle.
- Hand angles are never an input; there is no way to set them directly.

## Physical schema

None. The code representation is `lib/domain/hand_angles.dart` (`HandAngles`, `handAnglesFor`).
