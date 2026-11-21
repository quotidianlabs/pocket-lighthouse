# Pocket Lighthouse

An offline grid puzzle for iOS and Android. Play First Light in the Flutter
app, or try all 12 levels in the
[web playtest](https://lesnik512.github.io/pocket-lighthouse/). The
[bundled levels](lib/data/levels.dart) use [pure Dart rules](lib/domain/).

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

`flutter test integration_test/app_launch_test.dart` checks that First Light
can be solved, undone, and reset on a connected mobile device. CI runs it on
both mobile platforms.
