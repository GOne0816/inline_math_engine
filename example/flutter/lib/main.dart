import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:inline_math_engine/inline_math_engine.dart';

void main() => runApp(const MaterialApp(home: ExamplePage()));

class ExamplePage extends StatelessWidget {
  const ExamplePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Inline math')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: TextField(
            inputFormatters: [const MathFormatter()],
            keyboardType: TextInputType.multiline,
            maxLines: null,
            decoration: const InputDecoration(
              hintText: 'Try Lunch 250+100=',
            ),
          ),
        ),
      );
}

/// Only complete a freshly typed trigger. Leave selections, paste, undo,
/// composing text and expressions followed by more operands alone.
class MathFormatter extends TextInputFormatter {
  const MathFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final cursor = newValue.selection;
    final at = cursor.extentOffset;
    final text = newValue.text;
    if (!newValue.composing.isCollapsed ||
        !cursor.isCollapsed ||
        at < 1 ||
        at > text.length ||
        oldValue.text.length + 1 != text.length ||
        !oldValue.selection.isCollapsed ||
        oldValue.selection.extentOffset != at - 1 ||
        (text[at - 1] != '=' && text[at - 1] != '}')) {
      return newValue;
    }
    final start = text.lastIndexOf('\n', at - 1) + 1;
    final line = text.substring(start, at);
    final tail =
        RegExp(r'[ \t]*(?:\?[ \t]*)?(?=[\r\n)]|$)').matchAsPrefix(text, at);
    if (tail == null && text[at - 1] == '=') return newValue;
    final completed = InlineMath.complete(line);
    if (completed == line) return newValue;
    final placeholder = tail?.group(0) ?? '';
    final remove = text[at - 1] == '=' ? placeholder.indexOf('?') + 1 : 0;
    return TextEditingValue(
      text: text.replaceRange(start, at + remove, completed),
      selection: TextSelection.collapsed(offset: start + completed.length),
    );
  }
}
