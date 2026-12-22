import 'dart:js_interop';

import 'package:inline_math_engine/inline_math_engine.dart';

@JS('completeMath')
external set _completeMath(JSFunction callback);

JSString _complete(
  JSString input,
  JSNumber precision,
  JSString grouping,
  JSBoolean currency,
) => InlineMath.complete(
  input.toDart,
  precision: precision.toDartInt,
  grouping: DigitGrouping.values.byName(grouping.toDart),
  showCurrency: currency.toDart,
).toJS;

void main() {
  _completeMath = _complete.toJS;
}
