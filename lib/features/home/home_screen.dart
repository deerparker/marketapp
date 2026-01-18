import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'widgets/profile_icon_button.dart';
import '../auth/providers/auth_provider.dart';
import '../auth/models/user_persona.dart';
import '../banking/banking_provider.dart'; // Reuse transaction provider

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final persona = ref.watch(authProvider);
    final transactionsAsync = ref.watch(transactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: const [ProfileIconButton(), SizedBox(width: 8)],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome back,',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
                  ),
                  Text(
                    persona?.name ?? 'Guest',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // Persona Specific Widget
            if (persona != null) _buildPersonaWidget(context, persona),

            // Recent Transactions (Moved from Banking)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text(
                'Recent Transactions',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            transactionsAsync.when(
              data: (transactions) => ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: transactions.length > 5
                    ? 5
                    : transactions.length, // Limit to 5
                itemBuilder: (context, index) {
                  final transaction = transactions[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                      child: Icon(
                        transaction.isDebit
                            ? Icons.shopping_bag
                            : Icons.attach_money,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    title: Text(transaction.title),
                    subtitle: Text(transaction.subtitle),
                    trailing: Text(
                      '${transaction.isDebit ? "-" : "+"}${NumberFormat.simpleCurrency().format(transaction.amount)}',
                      style: TextStyle(
                        color: transaction.isDebit
                            ? Colors.black
                            : Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) =>
                  const Center(child: Text('Failed to load transactions')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPersonaWidget(BuildContext context, UserPersona persona) {
    IconData icon;
    String title;
    String message;
    Color color;

    switch (persona.id) {
      case 'student':
        icon = Icons.school;
        title = 'Student Benefits';
        message = 'Check out the latest discounts for students in your area.';
        color = Colors.orange;
        break;
      case 'professional':
        icon = Icons.trending_up;
        title = 'Investment Update';
        message = 'Your portfolio is up 2.4% this week. View details.';
        color = Colors.blue;
        break;
      case 'family':
        icon = Icons.house;
        title = 'Mortgage Rates';
        message = 'Review our new fixed-rate mortgages tailored for families.';
        color = Colors.green;
        break;
      case 'retiree':
        icon = Icons.beach_access;
        title = 'Pension Planning';
        message = 'Schedule a review with your pension advisor.';
        color = Colors.purple;
        break;
      default:
        icon = Icons.info;
        title = 'Update';
        message = 'Check your latest notifications.';
        color = Colors.grey;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: color, // Ensure fully opaque for text
                  ),
                ),
                const SizedBox(height: 4),
                Text(message, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Colors.grey),
        ],
      ),
    );
  }
}
