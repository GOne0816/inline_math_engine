/// Small, exact calculations in ordinary text, without a Flutter dependency.
library;

part 'src/parser.dart';

const _currencies = r'₹$€£¥₩₽';

/// Thousands separators in the displayed result. Input accepts both styles.
enum DigitGrouping {
  /// 1234567
  none,

  /// 1,234,567
  western,

  /// 12,34,567
  indian,
}

/// A successful calculation and its location in the original string.
final class MathResult {
  /// The exact source substring that was evaluated, excluding the label.
  final String expression;

  /// Rounded, formatted numeric text without a currency symbol.
  final String value;

  /// Inclusive UTF-16 offset of [expression].
  final int start;

  /// Exclusive UTF-16 offset of [expression].
  int get end => start + expression.length;

  /// The currency symbol found in the expression, or an empty string.
  final String currency;

  const MathResult._(this.expression, this.value, this.start, this.currency);
}

/// Evaluate arithmetic or add the answer to the end of a line of text.
///
/// Precision is the maximum number of decimal places, from 0 to 12.
/// Results are rounded to nearest with ties away from zero. Trailing
/// fractional zeros are removed. Postfix percent means division by 100.
abstract final class InlineMath {
  /// Evaluate a complete arithmetic expression without label or ID detection.
  ///
  /// Throws [FormatException] on invalid or oversized expressions and division
  /// by zero. [precision] outside 0–12 throws [RangeError].
  static String evaluate(
    String expression, {
    int precision = 12,
    DigitGrouping grouping = DigitGrouping.none,
  }) =>
      _Parser(expression).parse().display(precision, grouping);

  /// Sum up to 50 expressions, rounding only the final result.
  ///
  /// With [average] set, return the arithmetic mean instead. An empty mean,
  /// different currencies or invalid input throws [FormatException].
  static String aggregate(
    Iterable<String> expressions, {
    bool average = false,
    int precision = 12,
    DigitGrouping grouping = DigitGrouping.none,
  }) {
    var value = _Fraction(BigInt.zero, BigInt.one);
    var count = 0;
    var currency = '';
    for (final expression in expressions) {
      if (++count > 50) throw const FormatException('Too many expressions.');
      final parser = _Parser(expression);
      value = value.add(parser.parse());
      if (parser.currency.isNotEmpty) {
        if (currency.isNotEmpty && currency != parser.currency) {
          throw const FormatException('Different currencies in one total.');
        }
        currency = parser.currency;
      }
    }
    if (average) {
      if (count == 0) throw const FormatException('Empty average.');
      value = value.divide(_Fraction(BigInt.from(count), BigInt.one));
    }
    return value.display(precision, grouping);
  }

  static final _binary = RegExp(r'[0-9.)%][ \t]*[+−*/×÷-]');
  static final _boundary = RegExp(r'[\s:;,=\[{]');
  static final _date = RegExp(
    r'^(?:[0-9]{4}[-/.][0-9]{1,2}[-/.][0-9]{1,2}|[0-9]{1,2}[-/.][0-9]{1,2}[-/.](?:[0-9]{2}|[0-9]{4}))(?![0-9])',
  );
  static final _id = RegExp(r'^[+]?[0-9]{3,}(?:-[0-9]{3,})+$');
  static final _idLabel = RegExp(
    r'\b(?:id|sku|ticket|isbn|order|phone|ref|invoice|pin|zip|tracking|tel|code)\s*[:#-]?\s*$',
    caseSensitive: false,
  );

  /// Detect arithmetic ending on the last line of [text], before a trigger.
  ///
  /// Returns null for plain numbers, likely dates or identifiers, invalid
  /// arithmetic, and incomplete expressions. With [explicit] enabled the
  /// whole string is treated as arithmetic, bypassing these heuristics.
  static MathResult? calculate(
    String text, {
    int precision = 12,
    DigitGrouping grouping = DigitGrouping.none,
    bool explicit = false,
  }) {
    RangeError.checkValueInInterval(precision, 0, 12, 'precision');
    var end = text.length;
    while (end > 0 && (text[end - 1] == ' ' || text[end - 1] == '\t')) {
      end--;
    }
    var start = end;
    const allowed = '0123456789.,()+-−*/×÷% \t$_currencies';
    while (start > 0 && allowed.contains(text[start - 1])) {
      if (end - start >= 512 && text[start - 1].trim().isNotEmpty) return null;
      start--;
    }
    while (start < end && (text[start] == ' ' || text[start] == '\t')) {
      start++;
    }
    // A comma followed by whitespace belongs to the label, not the amount.
    if (start + 1 < end &&
        text[start] == ',' &&
        text[start + 1] == ' ' &&
        (start == 0 || !RegExp('[0-9]').hasMatch(text[start - 1]))) {
      start++;
      while (start < end && text[start] == ' ') {
        start++;
      }
    }
    if (end <= start || end - start > 512) return null;
    final expression = text.substring(start, end);
    if (explicit) {
      if (text.substring(0, start).trim().isNotEmpty) return null;
    } else {
      if (start > 0 && !_boundary.hasMatch(text[start - 1])) return null;
      if (!_binary.hasMatch(expression) ||
          _date.hasMatch(expression) ||
          _id.hasMatch(expression)) {
        return null;
      }
      final label = text.substring(start > 64 ? start - 64 : 0, start);
      if (_idLabel.hasMatch(label) &&
          RegExp(r'^[+0-9 -]+$').hasMatch(expression) &&
          expression.contains('-')) {
        return null;
      }
    }
    try {
      final parser = _Parser(expression);
      final value = parser.parse().display(precision, grouping);
      return MathResult._(expression, value, start, parser.currency);
    } on FormatException {
      return null;
    }
  }

  /// Complete a line ending in [trigger], or return [text] unchanged.
  ///
  /// A trailing question mark after the trigger is replaced. A final pair
  /// of double braces also requests an explicit calculation, e.g. {{8/4}}.
  /// Custom triggers are replaced by a standard equals sign in the output.
  static String complete(
    String text, {
    String trigger = '=',
    int precision = 12,
    DigitGrouping grouping = DigitGrouping.none,
    bool showCurrency = false,
  }) {
    if (trigger.isEmpty || trigger.contains('\n') || trigger.contains('\r')) {
      throw ArgumentError.value(
          trigger, 'trigger', 'Use a nonempty, single-line trigger.');
    }
    final end = text.trimRight();
    final braces = end.endsWith('}}');
    String before;
    String suffix;
    MathResult? result;
    if (braces) {
      final start = end.lastIndexOf('{{');
      if (start < 0 || end.length - start < 4) return text;
      result = calculate(end.substring(start + 2, end.length - 2),
          precision: precision, grouping: grouping, explicit: true);
      if (result == null) return text;
      before = end.substring(0, start) + result.expression;
      suffix = text.substring(end.length);
    } else {
      var typed = end;
      if (!typed.endsWith(trigger) && typed.endsWith('?')) {
        typed = typed.substring(0, typed.length - 1).trimRight();
      }
      if (!typed.endsWith(trigger)) return text;
      final raw = typed.substring(0, typed.length - trigger.length);
      before = raw.trimRight();
      if (raw.substring(before.length).contains(RegExp(r'[\r\n]'))) return text;
      result = calculate(before, precision: precision, grouping: grouping);
      if (result == null) return text;
      suffix = text.substring(end.length);
    }
    final symbol = showCurrency ? result.currency : '';
    return '$before = $symbol${result.value}$suffix';
  }
}
