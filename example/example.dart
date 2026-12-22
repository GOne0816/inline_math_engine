import 'package:inline_math_engine/inline_math_engine.dart';

void main() {
  final result = InlineMath.calculate('Protein 3150+1699');
  print(result?.value); // 4849
  print(InlineMath.complete('Lunch 250+150+100=')); // Lunch 250+150+100 = 500
  print(InlineMath.complete('Sale ₹1,25,000 × 90%=>',
      trigger: '=>', grouping: DigitGrouping.indian, showCurrency: true));
  // Sale ₹1,25,000 × 90% = ₹1,12,500
  print(InlineMath.complete('Ticket 123-456=')); // unchanged
  print(InlineMath.evaluate('1/3', precision: 2)); // 0.33
}
