# Architecture Definition (ADL): demo-symfony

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
src/
├── Controller/              HTTP only: read query, call the service, build the JSON response
└── Greeting/
    ├── Application/         GreetingService: validates input, orchestrates, throws InvalidRequest
    └── Domain/              pure PHP: part of day, language, greeting phrases

tools/
└── check_architecture.php   static checks for ARCH-01, ARCH-02, STD-02, STD-03, SOLID-05
```

## 4. Rules

| ID | Scope | Rule | Tier | Enforced by |
|----|-------|------|------|-------------|
| ARCH-01 | `src/Controller` | Controllers are `final`, end in `Controller`, and call `App\Greeting\Application\GreetingService`; they must not import `App\Greeting\Domain\*`. | static | `tools/check_architecture.php` |
| ARCH-02 | `src/Greeting/Domain` | No imports of `Symfony\*`. | static | `tools/check_architecture.php` |
| STD-01 | `src`, `tests`, `tools` | Code follows PSR-1 and PSR-12 (Symfony's own baseline). | static | `php-cs-fixer` with `@PSR12`, dry run |
| STD-02 | `src` | PSR-4: namespace is `App\` plus the path below `src/`, one class per file, file name equals class name. | static | `tools/check_architecture.php` |
| STD-03 | `src` | PSR-20: the current time is obtained only through an injected `Psr\Clock\ClockInterface`; no `new DateTime*`, `date()`, `time()` or `now()` calls. | static | `tools/check_architecture.php` |
| SOLID-01 | all classes | Single Responsibility: a class has one reason to change (controller = HTTP, service = use case, domain = rules). | review | PR review |
| SOLID-02 | `src/Greeting/Domain` | Open/Closed: a new language or part of day is added by adding a case or a phrase entry, not by editing control flow elsewhere. | review | PR review |
| SOLID-03 | interfaces, enums | Liskov Substitution: any implementation of an interface can replace another without callers changing behaviour. | review | PR review |
| SOLID-04 | interfaces | Interface Segregation: interfaces are small and role-specific; no class implements methods it does not use. | review | PR review |
| SOLID-05 | `src` | Dependency Inversion: dependencies arrive through the constructor and are typed by interface where one exists; no `ContainerInterface` or service locator in `src`. | static | `tools/check_architecture.php` |
| DRY-01 | `src`, `tests` | Every business rule, phrase, boundary and error message is defined once and reused; no copy-pasted logic. | review | PR review |
| GEN-01 | dependencies | Not approved in `tech-stack.md` -> needs a stack change first. | review | PR review |

## 5. Traceability

- Static rules are enforced by `tools/check_architecture.php` (or, for `STD-01`, by `php-cs-fixer`), which name the rule ID in every violation they report. The script's output for `STD-01` is prefixed with the ID by the CI step that runs the fixer.
- `review` rules (SOLID-01..04, DRY-01, GEN-01) are named in the PR checklist; reviewers cite the ID when they object.
- Only feature-level examples (`docs/<domain>/<feature>/examples.md`) are traced; domain-level examples are narrative.
- CI fails if:
  - the architecture check reports a violation, or
  - a `static` rule has no check in the script referencing its ID, or
  - a feature-level scenario has no feature test, or has more than one, or
  - a feature test has no matching scenario heading, or
  - a business rule (`BR-nn`) or edge case (`EC-nn`) in a feature's `description.md` has no scenario citing it in a `Covers:` line and is not marked `(open)` or `(no scenario: <reason>)`, or
  - a scenario has no `Covers:` line, or cites an ID that is defined neither in its feature's `description.md` nor here.
- The `tech-stack.md` vs `composer.json` drift check is planned but not implemented yet (see `TODOS.md`).

The script is regex-based, not AST-based, so it can be fooled (for example by a comment containing `use Symfony\...`); this is an accepted limitation for the demo. It is a CI check, not a unit test.

## 6. Change process

- SOLID and DRY are principles, so they are `review` rules except where a mechanical proxy exists (`SOLID-05`).
- Adding, changing or removing a rule needs reviewer sign-off.
