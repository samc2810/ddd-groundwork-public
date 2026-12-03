# Architecture Definition (ADL): demo-flutter

Compact, enforceable architecture rules. Not a formal grammar: a lightweight Markdown convention. Rule IDs are stable; never reuse one.

## 1. Technical Stack

See [`tech-stack.md`](tech-stack.md).

## 2. Enforcement tiers

| Tier | Meaning |
|------|---------|
| `static` | A tool or script can prove it from code. |
| `behavioural` | Needs a feature test that exercises behaviour. |
| `review` | No tool can check it; a human or AI reviewer does. |

## 3. Layers

```
lib/
├── domain/        pure Dart: time -> hand angles
├── ui/            widgets and the CustomPainter
└── main.dart      wiring

tool/
└── check_architecture.dart   static checks for ARCH-01, ARCH-02 and traceability
```

## 4. Rules

| ID | Scope | Rule | Tier | Enforced by |
|----|-------|------|------|-------------|
| ARCH-01 | `lib/ui`, `lib/domain` | Current time is obtained only through an injected `Now` function (`typedef Now = DateTime Function()`); `DateTime.now()` is called only in `main.dart`. | static | `tool/check_architecture.dart` |
| ARCH-02 | `lib/domain` | No imports of `package:flutter/*`. | static | `tool/check_architecture.dart` |
| ARCH-03 | `lib/domain` | Hand angles are computed in `lib/domain`, never in painting code. | review | PR review |
| ARCH-04 | clock widget | The display refreshes once per second and stops when the widget is disposed (no leaked timers). | behavioural | feature test |
| ARCH-05 | clock painting | `CustomPainter` only draws; it holds no time-keeping logic. | review | PR review |
| GEN-01 | dependencies | Not approved in `tech-stack.md` -> needs a stack change first. | review | PR review |

## 5. Traceability

- Feature test names contain the example scenario heading; tests for behavioural rules also carry the rule ID in brackets, e.g. `[ARCH-04]`.
- Only feature-level examples (`docs/<domain>/<feature>/examples.md`) are traced; domain-level examples are narrative.
- CI fails if:
  - a `static` or `behavioural` rule has no enforcing check or test referencing its ID, or
  - a test references an ID that does not exist here, or
  - a feature-level example scenario has no feature test, or has more than one, or
  - a feature test matches neither a scenario nor an ADL rule, or
  - a business rule (`BR-nn`) or edge case (`EC-nn`) in a feature's `description.md` has no scenario citing it in a `Covers:` line and is not marked `(open)` or `(no scenario: <reason>)`, or
  - a scenario has no `Covers:` line, or cites an ID that is defined neither in its feature's `description.md` nor here.
- The `tech-stack.md` vs `pubspec.yaml` drift check is planned but not implemented yet (see `TODOS.md`).

Static rules are checked by `tool/check_architecture.dart`, a plain Dart script (no dependencies) that scans `lib/` and `test/`, reports violations with their rule IDs, and also performs the traceability checks above. It is regex-based, not AST-based, so it can be fooled (for example by a comment containing `DateTime.now()`); this is an accepted limitation for the demo. It is a CI check, not a unit test.

## 6. Change process

- Adding, changing or removing a rule needs reviewer sign-off.
