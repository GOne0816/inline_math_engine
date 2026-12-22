# Contributing

Include a minimal input, expected result and a regression test for changes in expression detection. Use fictional examples without personal information. Keep the core independent of Flutter.

## Check the package

```sh
dart pub get
dart format lib test example/example.dart
dart analyze --fatal-infos lib
dart analyze --fatal-infos test
dart analyze --fatal-infos example/example.dart
dart test
dart run example/example.dart
dart pub publish --dry-run
```

## Check the optional Flutter example

```sh
cd example/flutter
flutter pub get
dart format lib test
flutter analyze --no-pub
flutter test --no-pub
```

## Playground and reviews

For questions or larger proposals, start a [discussion](https://github.com/GOne0816/inline_math_engine/discussions). For a reproducible issue or a concrete feature, use the [issue forms](https://github.com/GOne0816/inline_math_engine/issues/new/choose).

Run [the playground locally](playground/README.md) when changing the demo. It uses the version pinned in its own pubspec. Changes to the root library do not automatically appear in the demo.

Open a focused pull request against main. Include before and after examples and list the checks you ran. The Checks workflow runs Dart and Flutter tests. The Playground workflow deploys site changes merged into main.
