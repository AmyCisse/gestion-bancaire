// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:gestion_bancaire/main.dart';

void main() {
  testWidgets('App démarre correctement', (WidgetTester tester) async {
    // Build app
    await tester.pumpWidget(const BankingApp());

    // Vérifie que l'application se lance (tu peux adapter après)
    expect(find.text('BankApp'), findsOneWidget);
  });
}
