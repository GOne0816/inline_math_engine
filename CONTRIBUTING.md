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

The GitHub workflow runs checks only. Before the first public release, verify repository access, the package name and version, the changelog and the files listed by the dry run.
