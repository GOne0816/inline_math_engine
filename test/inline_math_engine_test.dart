import 'package:inline_math_engine/inline_math_engine.dart';
import 'package:test/test.dart';

void main() {
  group('exact arithmetic', () {
    for (final e in {
      '(1250 + 350) × 2': '3200',
      '2+3*4': '14',
      '(2+3)*4': '20',
      '0.1 + 0.2': '0.3',
      '1/3': '0.333333333333',
      '2/3': '0.666666666667',
      '200 × 10%': '20',
      '200 + 10%': '200.1',
      '-(3−5)÷.5': '4',
      '00012.50 + 0.50': '13',
      '99999999999999999999 + 1': '100000000000000000000',
      '1 / -2': '-0.5',
      '-0': '0',
      '.25%': '0.0025',
      ' 2\n + 3 ': '5',
      '₹(1,25,000+₹500)': '125500',
      r'$1,234,567.25 + 0.75': '1234568',
    }.entries) {
      test(e.key, () => expect(InlineMath.evaluate(e.key), e.value));
    }
    test('precision, ties, carry and negative zero', () {
      expect(InlineMath.evaluate('1/8', precision: 2), '0.13');
      expect(InlineMath.evaluate('-1/8', precision: 2), '-0.13');
      expect(InlineMath.evaluate('999.5', precision: 0), '1000');
      expect(InlineMath.evaluate('-0.01', precision: 1), '0');
      expect(() => InlineMath.evaluate('1', precision: -1), throwsRangeError);
      expect(
          () => InlineMath.calculate('1/3', precision: 13), throwsRangeError);
    });
    test('formatting', () {
      expect(InlineMath.evaluate('-12345678.9', grouping: DigitGrouping.indian),
          '-1,23,45,678.9');
      expect(InlineMath.evaluate('12345678.9', grouping: DigitGrouping.western),
          '12,345,678.9');
    });
    test('totals rounded only at end', () {
      expect(InlineMath.aggregate(['1/3', '1/3', '1/3']), '1');
      expect(InlineMath.aggregate(['₹100', '₹200'], average: true), '150');
      expect(InlineMath.aggregate([]), '0');
      expect(
          () => InlineMath.aggregate([], average: true), throwsFormatException);
      expect(
          () => InlineMath.aggregate(['₹200', '€50']), throwsFormatException);
      expect(() => InlineMath.aggregate(List.filled(51, '1')),
          throwsFormatException);
    });
    test('invalid input and parser limits', () {
      for (final input in [
        '',
        '1/0',
        '2(3)',
        '2**3',
        '1..2',
        'print(1)',
        '1e309',
        '12,34',
        '1,2,345',
        '100,00,000',
        '1,000,00,000',
        '12.2,50',
        '1,000,',
        '1%%',
        '2 +',
        '(2',
        '2)',
        r'$2 + €3',
        '${'(' * 33}1${')' * 33}',
        '-' * 33 + '1',
        '1' * 513,
        '1' * 129,
        '1+' * 256 + '1',
      ]) {
        expect(() => InlineMath.evaluate(input), throwsFormatException,
            reason: input);
      }
    });
  });
  group('editor', () {
    for (final item in {
      'Protein 3150+1699=': 'Protein 3150+1699 = 4849',
      'Kashish takes/returns 500+1200-300 = ?':
          'Kashish takes/returns 500+1200-300 = 1400',
      'Price: ₹(3150+1699) / 2=': 'Price: ₹(3150+1699) / 2 = 2424.5',
      'Discount 200 × 10%=': 'Discount 200 × 10% = 20',
      'Sale 200 × 10% + 5=': 'Sale 200 × 10% + 5 = 25',
      'Budget 1,200+300=': 'Budget 1,200+300 = 1500',
      'Rent, 100+200=': 'Rent, 100+200 = 300',
      'Total 123 - 456=': 'Total 123 - 456 = -333',
      'Total {{123-456}}': 'Total 123-456 = -333',
      'My note\n2+3=  ': 'My note\n2+3 = 5  ',
      'New ₹1,25,000 + 25,000=': 'New ₹1,25,000 + 25,000 = 150000',
    }.entries) {
      test(item.key, () {
        expect(InlineMath.complete(item.key), item.value);
        expect(InlineMath.complete(item.value), item.value);
      });
    }
    test('preserves offsets and labels in UTF-16 text', () {
      const input = '📒\nदूध ₹20+15 ';
      final result = InlineMath.calculate(input)!;
      expect(input.substring(result.start, result.end), '₹20+15');
      expect(result.currency, '₹');
      expect(result.value, '35');
    });
    test('custom output and triggers', () {
      expect(
          InlineMath.complete('Rent ₹1,25,000+25,000=>',
              trigger: '=>',
              grouping: DigitGrouping.indian,
              showCurrency: true),
          'Rent ₹1,25,000+25,000 = ₹1,50,000');
      expect(InlineMath.complete('1/3⚡', trigger: '⚡', precision: 2),
          '1/3 = 0.33');
      expect(InlineMath.complete('2+3=', trigger: '!'), '2+3=');
      expect(
          () => InlineMath.complete('2+3', trigger: ''), throwsArgumentError);
      expect(
          () => InlineMath.complete('2+3', trigger: '\n'), throwsArgumentError);
    });
    for (final input in [
      'SKU3150+1699=',
      'Amount 12,34+300=',
      'URL https://example.test/2+3=',
      'Check 15 / 0=',
      'Date 2026-12-22=',
      'Ticket 123-456=',
      'ID 12-10=',
      '12/06/2026=',
      '21-12-26=',
      'Phone 98765-43210=',
      '123-456=',
      'Protein 3150=',
      'Protein 3150+=',
      'Total 1++=',
      '2+3\n=',
      'hello=',
      'abc{{oops}}',
      'plain text',
      '1,25,00,1+2=',
      r'€2+$3=',
      '2+3==',
    ]) {
      test('ignore $input', () => expect(InlineMath.complete(input), input));
    }
    test('does not take partial result from very long input', () {
      expect(InlineMath.calculate('1' * 512 + '+1'), isNull);
      expect(InlineMath.calculate('a' * 10000 + ' 1+1')?.value, '2');
    });
  });
}
