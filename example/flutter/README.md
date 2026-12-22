# Flutter TextField example

Run `flutter pub get` and `flutter test` from this directory. The tests include a real TextField widget and editing across lines.

To try the demo on a device, create a Flutter app with `flutter create math_demo` outside this repository. Replace its `lib/main.dart` with [lib/main.dart](lib/main.dart) and add a local path dependency on the root of this repository. Run `flutter pub get` and `flutter run` in the demo app.

Use `inputFormatters: [const MathFormatter()]` on a multiline TextField. Type `Lunch 125+75=` at the end of a line or type `{{123-456}}` within a sentence. The example handles single-character insertions and skips multi-character paste and active keyboard composition.
