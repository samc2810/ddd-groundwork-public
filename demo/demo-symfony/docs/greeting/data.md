# Data: Greeting

Logical data model of the Greeting domain. Notation: Mermaid `erDiagram`, logical level only (see `constraints.md`, "Data model notation").

## Ownership

The Greeting domain **persists nothing**. It owns short-lived, in-memory concepts that are derived from the request and the server clock on every call; none is stored. This file exists to show the structure in a demo without a database; a real domain would list its persisted entities here.

## Model

```mermaid
erDiagram
    PART_OF_DAY ||--o{ GREETING : "selects wording of"
    LANGUAGE ||--o{ GREETING : "selects wording of"
    PART_OF_DAY {
        string value "morning, afternoon, evening"
    }
    LANGUAGE {
        string code "en, de"
    }
    GREETING {
        string name "1 to 50 characters"
        string text "e.g. Good morning, Ada!"
    }
```

## Field meaning and invariants

- **Part of day** is computed from the injected clock only, using the boundaries in [`description.md`](description.md).
- **Language** code is one of `en`, `de`; matching is case-insensitive, the default is `en`.
- **Greeting** name is non-blank and at most 50 characters.

## Physical schema

None. There is no database.
