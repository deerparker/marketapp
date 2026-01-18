import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:customer_app/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await dotenv.load(fileName: ".env.test");

    // Build our app and trigger a  frame.
    await tester.pumpWidget(const ProviderScope(child: BankApp()));
    await tester.pump(const Duration(seconds: 2)); // Wait for stubs

    // Verify that our app starts.
    expect(find.text('My Accounts'), findsWidgets);
  });
}
