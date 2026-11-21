# Pocket Lighthouse

An offline grid puzzle for iOS and Android. Open **Levels** to play any of the
12 boards. The app saves the selected level, lighthouse directions, and
completed levels on the device. Reset restarts the current board and preserves
its completion. Undo history lasts for the current app session.

The [web playtest](https://lesnik512.github.io/pocket-lighthouse/) is the
reference for the [bundled levels](lib/data/levels.dart) and
[pure Dart rules](lib/domain/).

## Development

Install Flutter 3.44.2 and [just](https://github.com/casey/just). Start an
Android emulator or iOS simulator, then run:

```sh
just install
flutter run
```

`just lint-ci` checks formatting and analysis. `just test` runs the unit and
widget tests, including a uniqueness check for each bundled level. To run the
coverage gate locally, install its pinned tool once with
`dart pub global activate coverde 0.4.0`, then run `just coverage`.

`flutter test integration_test/app_launch_test.dart` checks solving, undo,
reset, level selection, and progress restoration on a connected mobile
device. CI runs it on both mobile platforms.

See [Android beta releases](docs/android-release.md) for signed APKs and
the RuStore submission path.
