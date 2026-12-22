import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inline_math_field_example/main.dart';

void main() {
  TextEditingValue insert(
    String before,
    String after,
    String key, {
    bool composing = false,
  }) {
    final at = before.length;
    return const MathFormatter().formatEditUpdate(
      TextEditingValue(
        text: before + after,
        selection: TextSelection.collapsed(offset: at),
      ),
      TextEditingValue(
        text: before + key + after,
        selection: TextSelection.collapsed(offset: at + key.length),
        composing: composing
            ? TextRange(start: at, end: at + key.length)
            : TextRange.empty,
      ),
    );
  }

  test('preserves other lines and cursor after result', () {
    const before = '📒\nLunch 250+100';
    final result = insert(before, ' ?\nNext', '=');
    expect(result.text, '$before = 350\nNext');
    expect(result.selection.extentOffset, '$before = 350'.length);
  });
  test('skips composition, pasted text and middle of an operand', () {
    expect(insert('1+2', '', '=', composing: true).text, '1+2=');
    expect(insert('', '', '1+2=').text, '1+2=');
    expect(insert('1+2', '3', '=').text, '1+2=3');
  });
  test('supports explicit calculation before other text', () {
    expect(insert('Plan {{2+3}', ' days', '}').text, 'Plan 2+3 = 5 days');
  });
  testWidgets('typing equals in the field inserts a result', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ExamplePage()));
    final field = find.byType(TextField);
    await tester.enterText(field, 'Protein 3150+1699');
    await tester.enterText(field, 'Protein 3150+1699=');
    await tester.pump();
    expect(find.text('Protein 3150+1699 = 4849'), findsOneWidget);
  });
}
