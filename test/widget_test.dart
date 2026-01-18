// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:customer_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await dotenv.load(
      fileName:
          "/Users/garymclellan/Development/Projects/bank-market/customer-app/.env.test",
    );

    // Build our app and trigger a  frame.
    await tester.pumpWidget(const ProviderScope(child: BankApp()));
    await tester.pump(const Duration(seconds: 2)); // Wait for stubs

    // Verify that our app starts.
    expect(find.text('My Accounts'), findsWidgets);
  });
}
