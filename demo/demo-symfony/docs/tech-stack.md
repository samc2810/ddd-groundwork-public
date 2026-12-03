# Tech Stack

Policy, not inventory. `composer.json` is the source of truth for exact versions; this file declares what is **intended and allowed**.

## Stack

| Concern | Choice | Constraint |
|---------|--------|------------|
| Language | PHP | `>=8.4` |
| Framework | Symfony (`symfony/framework-bundle`) | `8.1.*` |
| Interface | JSON over HTTP | `JsonResponse`, no templates |
| Time source | `symfony/clock` (`Psr\Clock\ClockInterface`) | injected, never `new DateTime()` for "now" |
| Feature tests | PHPUnit + `WebTestCase` / `KernelBrowser` | `tests/Feature/`, one per example scenario |
| Architecture checks | `tools/check_architecture.php` | plain PHP script, no dependencies |
| Persistence | none | the app stores nothing |
| Coding standard | PSR-1, PSR-12, PSR-4, PSR-20 | enforced by `php-cs-fixer` (`@PSR12`) and `tools/check_architecture.php` |
| Manifest | `composer.json` | source of truth |

**Gherkin tooling: none approved.** Feature tests are written directly in PHPUnit and named after the scenario headings in the feature-level `examples.md` files (via `#[TestDox]`). The examples are Markdown; a Gherkin package would need duplicated `.feature` files (two sources of truth).

## Approved libraries (by purpose)

| Purpose | Library |
|---------|---------|
| Framework | `symfony/framework-bundle`, `symfony/runtime`, `symfony/console`, `symfony/dotenv`, `symfony/yaml`, `symfony/flex` (skeleton defaults) |
| Time | `symfony/clock` |
| Feature tests | `phpunit/phpunit`, `symfony/browser-kit` |
| Coding standard (dev only) | `friendsofphp/php-cs-fixer` |

## Forbidden / replaced

| Item | Reason |
|------|--------|
| Doctrine / any ORM or database | The app has no persistent data. |
| Twig, API Platform, Serializer, Validator, Security bundle | Not needed; validation is two explicit rules in the domain/application layer. |
| Reading the system time directly (`new DateTime()`, `date()`, `time()`) | Time must be injected (see the feature descriptions). |
| Unit-test packages and mocking libraries | Project policy is feature tests only (see `constraints.md`). |
| Gherkin/BDD packages (Behat, Codeception) | Scenarios stay in Markdown; tests are plain PHPUnit. |

## Adding a dependency

1. Check whether Symfony or PHP already covers the purpose.
2. If not, propose the addition in this file first.
3. Only then add it to `composer.json`.

## Drift check (CI)

_Planned, not implemented yet (see `TODOS.md`)._

Each constraint above must be satisfied by `composer.json`. Mismatch -> CI fails.
