part of '../inline_math_engine.dart';

// Adapted from Scribefold's bounded, exact arithmetic parser (MIT).
String _group(String digits, DigitGrouping grouping) {
  if (grouping == DigitGrouping.none || digits.length <= 3) return digits;
  final parts = [digits.substring(digits.length - 3)];
  final width = grouping == DigitGrouping.indian ? 2 : 3;
  for (var end = digits.length - 3; end > 0; end -= width) {
    parts.add(digits.substring(end < width ? 0 : end - width, end));
  }
  return parts.reversed.join(',');
}

class _Parser {
  final String source;
  int at = 0, depth = 0, tokens = 0;
  String currency = '';
  _Parser(this.source);

  _Fraction parse() {
    if (source.length > 512) {
      throw const FormatException('Expression exceeds 512 characters.');
    }
    final value = expression();
    space();
    if (at != source.length) throw const FormatException('Unexpected input.');
    return value;
  }

  // Reject malformed groups rather than silently changing the amount.
  static final _grouped = RegExp(
    r'^(?:[0-9]{1,3}(?:,[0-9]{3})+|[0-9]{1,2}(?:,[0-9]{2})*,[0-9]{3})$',
  );

  void space() {
    while (at < source.length && source[at].trim().isEmpty) {
      at++;
    }
  }

  bool take(String chars) {
    space();
    if (at == source.length || !chars.contains(source[at])) return false;
    if (++tokens > 256) throw const FormatException('Use fewer operations.');
    at++;
    return true;
  }

  _Fraction expression() {
    var value = term();
    while (true) {
      if (take('+')) {
        value = value.add(term());
      } else if (take('-−')) {
        value = value.add(term().negate());
      } else {
        return value;
      }
    }
  }

  _Fraction term() {
    var value = unary();
    while (true) {
      if (take('*×')) {
        value = value.multiply(unary());
      } else if (take('/÷')) {
        value = value.divide(unary());
      } else {
        return value;
      }
    }
  }

  _Fraction unary() {
    if (++depth > 32) {
      throw const FormatException('Too many nested operations.');
    }
    try {
      if (take('+')) return unary();
      if (take('-−')) return unary().negate();
      space();
      if (at < source.length && _currencies.contains(source[at])) {
        if (currency.isNotEmpty && currency != source[at]) {
          throw const FormatException(
              'Different currencies in one expression.');
        }
        currency = source[at++];
      }
      _Fraction value;
      if (take('(')) {
        value = expression();
        if (!take(')')) throw const FormatException('Close the bracket.');
      } else {
        space();
        final start = at;
        var dots = 0, digits = 0;
        while (at < source.length) {
          final c = source.codeUnitAt(at);
          if (c >= 48 && c <= 57) {
            digits++;
            at++;
          } else if (c == 44 && dots == 0) {
            at++;
          } else if (c == 46 && dots == 0) {
            dots++;
            at++;
          } else {
            break;
          }
        }
        if (digits == 0) throw const FormatException('Enter a number.');
        final raw = source.substring(start, at);
        if (raw.contains(',') && !_grouped.hasMatch(raw.split('.').first)) {
          throw const FormatException('Invalid digit grouping.');
        }
        final number = raw.replaceAll(',', '');
        final dot = number.indexOf('.');
        value = _Fraction(
          BigInt.parse(number.replaceAll('.', '')),
          BigInt.from(10).pow(dot < 0 ? 0 : number.length - dot - 1),
        );
      }
      // Percentage always means ÷100: 200 × 10% = 20; 200 + 10% = 200.1.
      if (take('%')) {
        value = value.divide(_Fraction(BigInt.from(100), BigInt.one));
      }
      return value;
    } finally {
      depth--;
    }
  }
}

class _Fraction {
  final BigInt n, d;
  factory _Fraction(BigInt numerator, BigInt denominator) {
    if (denominator == BigInt.zero) {
      throw const FormatException('Cannot divide by zero.');
    }
    if (numerator.bitLength > 4096 || denominator.bitLength > 4096) {
      throw const FormatException('Result is too large.');
    }
    final gcd = numerator.gcd(denominator);
    return _Fraction._(
      numerator ~/ gcd * BigInt.from(denominator.sign),
      denominator.abs() ~/ gcd,
    );
  }
  const _Fraction._(this.n, this.d);
  _Fraction negate() => _Fraction(-n, d);
  _Fraction add(_Fraction b) => _Fraction(n * b.d + b.n * d, d * b.d);
  _Fraction multiply(_Fraction b) => _Fraction(n * b.n, d * b.d);
  _Fraction divide(_Fraction b) => _Fraction(n * b.d, d * b.n);
  String display(int precision, DigitGrouping grouping) {
    RangeError.checkValueInInterval(precision, 0, 12, 'precision');
    final scale = BigInt.from(10).pow(precision);
    final scaled = n.abs() * scale;
    var rounded = scaled ~/ d;
    if ((scaled % d) * BigInt.two >= d) rounded += BigInt.one;
    final whole = rounded ~/ scale;
    if (whole.toString().length > 128) {
      throw const FormatException('Result is too large.');
    }
    final fraction = (rounded % scale)
        .toString()
        .padLeft(precision, '0')
        .replaceFirst(RegExp(r'0+$'), '');
    return '${n.isNegative && rounded != BigInt.zero ? '-' : ''}${_group(whole.toString(), grouping)}${fraction.isEmpty ? '' : '.$fraction'}';
  }
}
