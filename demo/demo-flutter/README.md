# demo-flutter

Mini demo of DDD Groundwork: a Flutter app with **one feature**, a small analogue clock showing the current time.

> **Status: implemented from the documents.** The app, its feature tests and the architecture check were built from the Groundwork documents in this folder. Verified with Flutter 3.38.5 / Dart 3.10.4.

## What to read, in order

1. [`AGENTS.md`](AGENTS.md): agent entry point
2. [`constraints.md`](constraints.md): process rules, including the testing policy (feature tests only)
3. [`docs/tech-stack.md`](docs/tech-stack.md): what we build with
4. [`docs/architecture.adl.md`](docs/architecture.adl.md): rules the code must obey
5. [`docs/clock/description.md`](docs/clock/description.md) and [`examples.md`](docs/clock/examples.md): the domain
6. [`docs/clock/analog-clock/`](docs/clock/analog-clock/): the feature spec and its examples

## Run it

```
flutter pub get
flutter test                           # feature tests (one per scenario)
dart run tool/check_architecture.dart  # ADL static rules + traceability
flutter analyze                        # zero warnings
flutter run -d linux                   # see the clock (needs the Linux desktop toolchain)
```

## Definition of done

Every scenario in `docs/clock/analog-clock/examples.md` has a passing feature test, every business rule and edge case is cited by a scenario, and every ADL rule marked `static` or `behavioural` is enforced and traceable.
