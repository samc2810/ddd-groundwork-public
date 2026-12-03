# Orders: Changelog

Changes to **existing** features of this domain, newest first. Format based on [Keep a Changelog](https://keepachangelog.com/).
New features are not logged here; they appear in the Features table of [`description.md`](description.md).

<!-- Example entries below are illustrative. Replace with your own. -->

## 2026-01-20

### Changed
- [Order cancellation](_example-feature/description.md): a `confirmed` order can no longer be cancelled; only `pending` orders can. (Jane Doe, PROJ-XXX)

### Fixed
- [Order cancellation](_example-feature/description.md): cancelling another tenant's order returned "forbidden"; it now appears as not found. (Jane Doe, PROJ-XXX)

## 2026-01-08

### Removed
- Order export: replaced by the reporting domain. (Jane Doe, PROJ-XXX)

<!--
Rules (see "Changelog" in constraints.md):
- One section per date (`## YYYY-MM-DD`), newest first. With releases: `## 1.4.0 - YYYY-MM-DD`.
- Categories, in this order, only those needed: Changed, Deprecated, Removed, Fixed.
- One entry per change a user of the feature would notice. No entry for refactorings or wording fixes.
- An entry starts with a link to the feature description, which holds the detail.
  A removed feature is plain text, because its folder is gone.
- An entry ends with (author, ticket). The author is the git user name unless stated otherwise.
-->
