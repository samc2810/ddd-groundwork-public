# Domain: Greeting

Greeting a person by name, with wording that depends on the time of day and the chosen language.

## Scope

**In scope:** returning a greeting as JSON for a given name, part of day and language (`en`, `de`).
**Out of scope:** authentication, persistence, user accounts, other languages, time zones other than the server's, rendering HTML.

## Key Concepts

- **Greeting**: the sentence returned to the client, e.g. `Good morning, Ada!`.
- **Name**: the person to greet; required, at most 50 characters.
- **Part of day**: `morning` 05:00-11:59, `afternoon` 12:00-17:59, `evening` 18:00-04:59, derived from the server's current local time.
- **Language**: `en` (default) or `de`.

## Features

| Feature | Status |
|---------|--------|
| [Greet by time](greet-by-time/description.md) | Draft |
| [Greet language](greet-language/description.md) | Draft |

## Jira Stories

| Key | Summary | Status |
|-----|---------|--------|
| DEMO-2 | Greeting API (placeholder key) | To Do |

## Related Domains

None.
