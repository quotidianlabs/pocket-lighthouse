# Pocket Lighthouse

Read [CONTEXT.md](CONTEXT.md) before naming puzzle concepts or changing the
rules. The [web playtest](https://lesnik512.github.io/pocket-lighthouse/) is the
reference for level behavior.

Use [Justfile](Justfile) for local checks and [CI](.github/workflows/ci.yml) for
the Flutter pin and device checks. Create branches from synced `main` and
deliver changes through pull requests.

As gameplay is added, put the rules in pure Dart under `lib/domain/`, rendering
and input under `lib/ui/`, and bundled levels or local saves under `lib/data/`.
Keep `lib/main.dart` as the composition root. Flutter and storage dependencies
belong outside the puzzle rules.
