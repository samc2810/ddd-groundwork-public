# demo-symfony

Mini demo of DDD Groundwork: a Symfony 8.1 JSON API with **one endpoint** and **two features**: greet a name by time of day, and choose the language (`en`, `de`).

> **Status: implemented from the documents.** Domain docs were planned with the `groundwork-plan` skill, then the app, its feature tests and the architecture check were built from them. Verified with PHP 8.4 and Symfony 8.1.

## What to read, in order

1. [`AGENTS.md`](AGENTS.md): agent entry point
2. [`constraints.md`](constraints.md): process rules, including the testing policy (feature tests only)
3. [`docs/tech-stack.md`](docs/tech-stack.md): what we build with
4. [`docs/architecture.adl.md`](docs/architecture.adl.md): rules the code must obey (layers, SOLID, DRY, PSR)
5. [`docs/greeting/`](docs/greeting/): the domain and its features [Greet by time](docs/greeting/greet-by-time/) and [Greet language](docs/greeting/greet-language/)

## Run it

Needs PHP >= 8.4 and Composer. Without them on the host, prefix commands with
`docker run --rm -u $(id -u):$(id -g) -v "$PWD":/app -w /app php:8.4-cli` (Composer: image `composer:2`).

```
cp .env.example .env                               # local placeholder settings
composer install
php bin/phpunit                                    # feature tests (one per scenario)
php tools/check_architecture.php                   # ADL static rules + traceability
vendor/bin/php-cs-fixer fix --dry-run --diff       # PSR-12 (STD-01)
php -S 127.0.0.1:8000 -t public                    # then: curl '127.0.0.1:8000/api/greeting?name=Ada&lang=de'
```

## Definition of done

Every scenario in the feature-level `examples.md` files has exactly one passing feature test, every business rule and edge case is cited by a scenario, and every ADL rule marked `static` is enforced and traceable.
