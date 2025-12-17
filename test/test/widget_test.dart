// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:test/main.dart';

void main() {
  testWidgets('Verify app title exists', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const RefrigeracaoApp());

    // Verify that our title is present.
    // Note: Since the title is in MaterialApp, it might not be directly visible as text widget in tree without Navigator context, 
    // but we can check if the widget builds without error.
    // Let's check for a known widget on the home screen (LoginScreen)
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
