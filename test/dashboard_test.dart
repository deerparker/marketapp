import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:customer_app/features/home/home_screen.dart';
import 'package:customer_app/features/home/swappable_dashboard/swappable_dashboard.dart';
import 'package:customer_app/features/banking/banking_provider.dart';
import 'package:customer_app/features/auth/providers/auth_provider.dart';
import 'package:customer_app/features/auth/models/user_persona.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('HomeScreen renders DashboardArea with default widgets', (
    WidgetTester tester,
  ) async {
    // Mock Transaction Data
    final mockTransactions = [
      Transaction(
        id: '1',
        title: 'Coffee',
        subtitle: 'Cafe',
        amount: 5.50,
        date: DateTime.now(),
        isDebit: true,
      ),
    ];
    final mockAccount = Account(
      id: '1',
      name: 'Main',
      balance: 1250.00,
      accountNumber: '**** 1234',
    );

    final mockPersona = UserPersona(
      id: 'check',
      name: 'Test User',
      segment: 'Test Segment',
      description: 'Test Description',
      avatarChar: 'T',
      preferredMarketplaceCategory: 'Test',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Provide dummy user state. Check if authProvider is a StateNotifier or just a provider. It's likely a StateNotifierProvider<AuthNotifier, UserPersona?>
          // We can override the notifier or the state if it allows.
          // If it's a StateNotifierProvider, we override it with a mock notifier or state.
          // Assuming StateNotifierProvider<AuthNotifier, UserPersona?>:
          authProvider.overrideWith(() => MockAuthNotifier(mockPersona)),

          // Provide dummy banking data
          transactionsProvider.overrideWith(
            (ref) => Future.value(mockTransactions),
          ),
          accountProvider.overrideWith((ref) => Stream.value(mockAccount)),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Header
    expect(find.text('Welcome back,'), findsOneWidget);
    expect(find.text('Test User'), findsOneWidget);

    // Verify DashboardArea exist
    expect(find.byType(DashboardArea), findsOneWidget);

    // Verify Widgets from default state (Balance, Life Events, Transactions, Services)
    expect(
      find.text('Current Account'),
      findsOneWidget,
    ); // Balance Widget Title
    expect(find.text('Up Next'), findsOneWidget);
    expect(
      find.text('Recent Activity'),
      findsOneWidget,
    ); // Transactions Widget Title
    expect(find.text('Chat'), findsOneWidget);

    // Check content inside widgets
    expect(find.text('Coffee'), findsOneWidget);
    expect(find.text('\$1,250.00'), findsOneWidget);

    // Verify Customize Button
    expect(find.text('Customize'), findsOneWidget);

    // Tap Customize
    await tester.tap(find.text('Customize'));
    await tester.pump(const Duration(milliseconds: 500));

    // Allow async operations to complete
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // Expect visuals to change (Unlock mode)
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Add Row'), findsOneWidget);
  });
}

// Mock Notifier
class MockAuthNotifier extends AuthNotifier {
  final UserPersona? _initialState;
  MockAuthNotifier(this._initialState) : super();

  @override
  UserPersona? build() {
    return _initialState;
  }
}
