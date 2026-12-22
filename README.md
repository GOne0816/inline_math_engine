# inline_math_engine

[![pub.dev version](https://img.shields.io/pub/v/inline_math_engine?label=pub.dev&color=0175C2)](https://pub.dev/packages/inline_math_engine)
[![Pub points](https://img.shields.io/pub/points/inline_math_engine?label=pub%20points&color=198754)](https://pub.dev/packages/inline_math_engine/score)
[![Dart and Flutter checks](https://github.com/GOne0816/inline_math_engine/actions/workflows/checks.yml/badge.svg?branch=main)](https://github.com/GOne0816/inline_math_engine/actions/workflows/checks.yml)
[![Playground deployment](https://github.com/GOne0816/inline_math_engine/actions/workflows/pages.yml/badge.svg?branch=main)](https://github.com/GOne0816/inline_math_engine/actions/workflows/pages.yml)

Complete arithmetic as people type in a note, checklist, or expense field. `Lunch 250+150=` becomes `Lunch 250+150 = 400`. The label stays intact.

**[Try the playground](https://gone0816.github.io/inline_math_engine/)** · [API reference](https://pub.dev/documentation/inline_math_engine/latest/) · [Flutter example](https://github.com/GOne0816/inline_math_engine/tree/main/example/flutter) · [Discussions](https://github.com/GOne0816/inline_math_engine/discussions)

[![Live playground completing a shopping list, applying a discount, splitting a bill and leaving a date unchanged](https://raw.githubusercontent.com/GOne0816/inline_math_engine/main/.github/media/playground.gif)](https://gone0816.github.io/inline_math_engine/)

## Install

The core requires Dart 3.4 or later and has no runtime dependencies. It uses exact fractions and never executes input as code.

| Project | Command |
| --- | --- |
| Dart | `dart pub add inline_math_engine` |
| Flutter | `flutter pub add inline_math_engine` |

## Quick start

```dart
import 'package:inline_math_engine/inline_math_engine.dart';

void main() {
  print(InlineMath.complete('Protein 3150+1699=')); // Protein 3150+1699 = 4849
  final result = InlineMath.calculate('Lunch 250+150');
  print(result?.value); // 400

  print(InlineMath.complete(
    'Sale ₹1,25,000 × 90%=>',
    trigger: '=>',
    grouping: DigitGrouping.indian,
    showCurrency: true,
  )); // Sale ₹1,25,000 × 90% = ₹1,12,500

  print(InlineMath.evaluate('1/3', precision: 2)); // 0.33
  print(InlineMath.aggregate(['1/3', '2/3'])); // 1
}
```

## Choose an API

| Method | Input | Output |
| --- | --- | --- |
| `calculate` | Text before the trigger | A nullable result with the expression, UTF-16 start and end offsets, currency and formatted value |
| `complete` | Text ending in a trigger, optionally followed by `?` | The completed text, or the original input if the engine cannot confidently calculate |
| `evaluate` | An arithmetic expression without a label | A numeric string, or a `FormatException` for invalid input |
| `aggregate` | Up to 50 expressions | The exact sum rounded once for display, or the mean with `average: true` |

## How detection works

Only the arithmetic suffix of the current line is considered. Use a space or colon between the label and the expression. The default trigger is `=`. A custom trigger also produces a standard equals sign in the result.

| Input | Default output |
| --- | --- |
| `Rent 1,200+300 = ?` | `Rent 1,200+300 = 1500` |
| `Discount 200 × 10%=` | `Discount 200 × 10% = 20` |
| `Date 2026-12-22=` | Unchanged |
| `Ticket 123-456=` | Unchanged |
| `SKU3150+1699=` | Unchanged |
| `Total {{123-456}}` | `Total 123-456 = -333` |
| `Total 15/0=` | Unchanged |

Detection is heuristic. For example, two long digit groups joined by a hyphen can look like an ID. Use spaces around the operator, double braces, or `evaluate` to request subtraction explicitly. Short ambiguous expressions such as `12/5` are treated as division. For fields containing arbitrary identifiers, prefer explicit input.

## Numbers and limits

- Use ASCII digits, a decimal point, parentheses, unary signs and `+ - − * × / ÷`. Postfix `%` always divides by 100, so `200 + 10%` gives `200.1`. Use `200 × 1.10` for a 10% increase.
- Input accepts Western and Indian comma groups. Output defaults to ungrouped. Set `grouping` to `DigitGrouping.indian` or `DigitGrouping.western`.
- Prefix amounts with ₹, $, €, £, ¥, ₩ or ₽. Symbols are labels only. Different symbols in one calculation are rejected. No currency conversion is performed.
- Set `precision` from 0 to 12 decimal places (default 12). Ties round away from zero and trailing fractional zeros are omitted.
- Expressions are limited to 512 UTF-16 code units, 32 levels of nesting and 256 operator or punctuation tokens. Intermediate fractions are bounded and results allow up to 128 whole digits.

## Flutter integration

For a plain `TextField`, copy the [example formatter](https://github.com/GOne0816/inline_math_engine/blob/main/example/flutter/lib/main.dart) into your app and attach it with `inputFormatters: [const MathFormatter()]`. The formatter lives in the example. The core package has no Flutter imports.

For a rich text editor, call `calculate` on the current line up to the caret, before inserting the equals sign. Insert only the returned answer so the existing text keeps its formatting.

```dart
import 'package:inline_math_engine/inline_math_engine.dart';

String onEquals(String beforeCaret) {
  final match = InlineMath.calculate(beforeCaret);
  if (match == null) return '=';
  final space = beforeCaret.endsWith(' ') ? '' : ' ';
  return '${space}= ${match.value}';
}

void main() {
  print(onEquals('Lunch 250+150')); // " = 400"
  print(onEquals('Ticket 123-456')); // "="
}
```

Wait for keyboard composition to finish. Check that the caret is at the end of the expression and apply the edit as one undoable change. The [Scribefold integration](https://github.com/GOne0816/scribefold/blob/main/lib/features/notes/domain/calculation.dart) shows how to handle explicit braces as well.

## Troubleshooting

| Symptom | What to check |
| --- | --- |
| `complete` returns the original line | Include the final trigger. Use `calculate` for a preview before the trigger. |
| `calculate` returns null | Check the label boundary, comma grouping, and date or ID patterns. Try `evaluate` on the expression alone to see a parsing error. |
| A currency symbol is missing | Set `showCurrency: true` in `complete`. For `calculate`, read the separate `currency` field. |
| A total differs from a sum of displayed values | `aggregate` rounds once at the end. Pass the original expressions to retain precision. |

## Questions and contributions

Ask a [usage question](https://github.com/GOne0816/inline_math_engine/discussions), [report a bug](https://github.com/GOne0816/inline_math_engine/issues/new?template=bug_report.yml), or [suggest a feature](https://github.com/GOne0816/inline_math_engine/issues/new?template=feature_request.yml). Use fictional inputs in public examples. See the [contribution guide](https://github.com/GOne0816/inline_math_engine/blob/main/CONTRIBUTING.md) for local checks.

## Origin and license

Extracted from [Scribefold](https://github.com/GOne0816/scribefold/blob/main/lib/features/notes/domain/calculation.dart). Distributed under the [MIT License](LICENSE).
