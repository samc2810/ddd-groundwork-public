# Tech Stack

Policy, not inventory. `pubspec.yaml` is the source of truth for exact versions; this file declares what is **intended and allowed**.

## Stack

| Concern | Choice | Constraint |
|---------|--------|------------|
| Language | Dart | current stable, null safety on |
| Framework | Flutter | current stable |
| Target platforms | Android, Linux desktop | `android/` and `linux/` folders; no iOS, web or other desktop targets |
| Rendering of the clock | `CustomPainter` | built in |
| Feature tests | `flutter_test` widget-driven tests (`test/features/`) | SDK; one per example scenario |
| Static analysis | `flutter_analyze` with `flutter_lints` | zero warnings |
| Architecture checks | `tool/check_architecture.dart` | plain Dart script, no dependencies |
| Time source | own `typedef Now = DateTime Function()` | no clock package |
| Manifest | `pubspec.yaml` | source of truth |

**Gherkin tooling: none approved.** Feature tests are written directly in Dart and named after the scenario headings in the feature-level `examples.md` files. The examples are Markdown, so a Gherkin package would need duplicated `.feature` files (two sources of truth) plus `build_runner`. Candidates if this changes: `bdd_widget_test`, `bdd_flutter` (not evaluated for maintenance or Flutter compatibility).

## Approved libraries (by purpose)

| Purpose | Library |
|---------|---------|
| Lints | `flutter_lints` |
| Feature tests | `flutter_test` (SDK) |

No state management, routing or networking libraries are approved: the app does not need them.

## Forbidden / replaced

| Item | Reason |
|------|--------|
| Third-party clock or time-display packages | The feature is the demo; building it is the point. |
| Unit-test packages beyond what the SDK test runner needs | Project policy is feature tests only (see `constraints.md`). |
| Reading the system time directly in UI code | Time must be injectable (see ADL `ARCH-01`). |
| Gherkin/BDD generator packages and `build_runner` for tests | Scenarios stay in Markdown; tests are plain Dart (see above). |
| `custom_lint`-based lint packages | Lint tooling is in flux; architecture checks use the plain script instead. |

## Adding a dependency

1. Check whether the SDK already covers the purpose.
2. If not, propose the addition in this file first.
3. Only then add it to `pubspec.yaml`.

## Drift check (CI)

_Planned, not implemented yet (see `TODOS.md`)._

Each constraint above must be satisfied by `pubspec.yaml`. Mismatch -> CI fails.
