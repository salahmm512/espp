import 'package:esp32_alu_studio/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders ALU screen and calculates result in demo mode',
      (WidgetTester tester) async {
    await tester.pumpWidget(const Esp32AluApp());

    expect(find.text('ESP32 4-Bit ALU'), findsOneWidget);
    expect(find.text('غير متصل'), findsOneWidget);
    expect(find.text('JSON: {"A":0,"B":0,"S":0,"Cin":0,"M":0}'), findsOneWidget);

    // Enable demo mode
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(find.text('تجربة'), findsOneWidget);

    // Increment A twice using the first '+' stepper button
    await tester.ensureVisible(find.text('+').first);
    await tester.tap(find.text('+').first);
    await tester.pump();
    await tester.tap(find.text('+').first);
    await tester.pump();

    // Increment B once using the second '+' stepper button
    await tester.ensureVisible(find.text('+').last);
    await tester.tap(find.text('+').last);
    await tester.pump();

    // Toggle M to 1
    await tester.ensureVisible(find.text('M'));
    await tester.tap(find.text('M'));
    await tester.pump();

    expect(find.text('JSON: {"A":2,"B":1,"S":0,"Cin":0,"M":1}'), findsOneWidget);

    // Send and verify simulated result F = 3 (0011)
    await tester.ensureVisible(find.text('Send — إرسال JSON وقراءة النتيجة'));
    await tester.tap(find.text('Send — إرسال JSON وقراءة النتيجة'));
    await tester.pumpAndSettle();

    expect(find.text('F = 3 (0011)'), findsOneWidget);
  });
}
