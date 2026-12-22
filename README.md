# inline_math_engine

Turn `Lunch 250+150+100=` into `Lunch 250+150+100 = 500` while keeping the label intact.

A pure Dart library for note editors, checklists and expense fields. It evaluates a small arithmetic grammar with exact fractions. It has no runtime dependencies and never runs the input as code.

**[Try the live playground](https://gone0816.github.io/inline_math_engine/)** · [Dart API](https://pub.dev/documentation/inline_math_engine/latest/)

## Install

Add the package from [pub.dev](https://pub.dev/packages/inline_math_engine) to a Dart project.

```sh
dart pub add inline_math_engine
```

In a Flutter project, use `flutter pub add inline_math_engine`.

## Try it

From a checkout of this repository, run `dart pub get` followed by `dart run example/example.dart`.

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

## Flutter

See the [Flutter TextField example](https://github.com/GOne0816/inline_math_engine/tree/main/example/flutter) for a `TextInputFormatter` that preserves the cursor and skips active IME composition. The example is separate so Dart applications can use the core without Flutter.

## Origin and license

Extracted from [Scribefold](https://github.com/GOne0816/scribefold/blob/main/lib/features/notes/domain/calculation.dart). Distributed under the [MIT License](LICENSE).
