# Inline Math Playground

[Open the playground](https://gone0816.github.io/inline_math_engine/)

The demo compiles the published package from pub.dev to JavaScript with Dart. The page passes the input and selected options to `InlineMath.complete`. All calculations run in the browser.

## Local development

Run these commands in `playground/`.

```sh
dart pub get
dart analyze --fatal-infos
dart compile js -O2 --no-source-maps -o site/engine.js main.dart
```

Open `site/index.html` in a browser. For clipboard access, serve the directory from localhost or HTTPS.

## Deployment

The Pages workflow builds from the pinned package version and uploads only the static site on pushes to main. When upgrading the dependency, update the version label in `site/index.html` and check the examples and copy buttons.

Space Grotesk and JetBrains Mono are bundled with their SIL Open Font Licenses in [site/fonts](site/fonts/).
