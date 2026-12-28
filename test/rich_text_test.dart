import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:verbos_app/features/courses/widgets/rich_text.dart';

void main() {
  testWidgets('RichTextWidget renders color markup without code', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RichTextWidget(text: 'Texto [red]rojo[/red] normal'),
        ),
      ),
    );

    final text = tester.widget<Text>(find.byType(Text));
    final span = text.textSpan! as TextSpan;

    expect(span.toPlainText(), 'Texto rojo normal');
    expect(span.children, hasLength(3));
    expect((span.children![1] as TextSpan).style?.color, Colors.red);
  });

  testWidgets('RichTextWidget parses a hexadecimal color', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RichTextWidget(text: 'Texto [color=#FF000]rojo[/color]'),
        ),
      ),
    );

    final text = tester.widget<Text>(find.byType(Text));
    final span = text.textSpan! as TextSpan;

    expect(span.toPlainText(), 'Texto rojo');
    expect(
      (span.children![1] as TextSpan).style?.color,
      const Color(0xFFFF0000),
    );
  });
}
