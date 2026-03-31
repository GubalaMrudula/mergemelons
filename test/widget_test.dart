// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:merge_melons/main.dart';

void main() {
  testWidgets('Merge Melons app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ProviderScope(child: MergeMelonsApp()));

    // Wait for animations to complete (handles the Future.delayed timer in main menu)
    await tester.pumpAndSettle();

    // Verify that our main menu appears
    expect(find.text('Merge Melons'), findsOneWidget);
    expect(find.text('Drop, Merge, Score!'), findsOneWidget);
  });
}
