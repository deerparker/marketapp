import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../banking/banking_provider.dart';
import '../models/items.dart';
import 'dashboard_widget_container.dart';

// --- Configurable Account Widget ---
class AccountWidget extends ConsumerWidget {
  final ItemData item;
  final VoidCallback? onTap;
  const AccountWidget({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsProvider); // Watch all accounts
    final viewType = item.config['viewType'] ?? 'balance';
    final accountId = item.config['accountId']; // Get the selected account ID

    print(
      'DEBUG AccountWidget: Looking for accountId=$accountId, config=${item.config}',
    );

    return accountsAsync.when(
      data: (accounts) {
        print(
          'DEBUG AccountWidget: Available accounts: ${accounts.map((a) => 'id=${a.id}, name=${a.name}').toList()}',
        );

        if (accounts.isEmpty) {
          // No accounts in database
          return DashboardWidgetContainer(
            onTap: onTap,
            title: 'No Account',
            color: item.color,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'No accounts\nCreate an account in Banking',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
              ),
            ),
          );
        }

        // Find the specific account by ID, or use first account as fallback
        final Account account;
        if (accountId == null ||
            accountId == 'preview' ||
            accountId == 'default') {
          // No specific account selected, use first available
          account = accounts.first;
          print(
            'DEBUG AccountWidget: Using first account because accountId was $accountId',
          );
        } else {
          account = accounts.firstWhere(
            (a) => a.id == accountId,
            orElse: () {
              print(
                'DEBUG AccountWidget: No match found for accountId=$accountId, using first account',
              );
              return accounts.first;
            },
          );
        }

        print(
          'DEBUG AccountWidget: Selected account: id=${account.id}, name=${account.name}, balance=${account.balance}',
        );

        // Use account name in title
        final title = viewType == 'transactions'
            ? '${account.name} Activity'
            : account.name;

        return DashboardWidgetContainer(
          onTap: onTap,
          title: title,
          color: item.color,
          child: viewType == 'transactions'
              ? _buildTransactionsView(ref)
              : _buildBalanceView(context, account),
        );
      },
      loading: () => DashboardWidgetContainer(
        onTap: onTap,
        title: 'Loading...',
        color: item.color,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (_, __) => DashboardWidgetContainer(
        onTap: onTap,
        title: 'Error',
        color: item.color,
        child: const Center(
          child: Icon(Icons.error_outline, color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildBalanceView(BuildContext context, Account account) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            NumberFormat.simpleCurrency().format(account.balance),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          account.accountNumber,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: Colors.grey, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildTransactionsView(WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsProvider);
    return transactionsAsync.when(
      data: (transactions) {
        if (transactions.isEmpty) {
          return const Center(child: Text('No recent transactions'));
        }
        // Show top 3 max
        final display = transactions.take(3).toList();
        return ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          itemCount: display.length,
          separatorBuilder: (_, __) => const Divider(height: 12),
          itemBuilder: (context, index) {
            final t = display[index];
            return Row(
              children: [
                Icon(
                  t.isDebit ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 16,
                  color: t.isDebit ? Colors.red[300] : Colors.green[300],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
                Text(
                  NumberFormat.simpleCurrency(
                    decimalDigits: 0,
                  ).format(t.amount),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: t.isDebit ? Colors.black87 : Colors.green[700],
                  ),
                ),
              ],
            );
          },
        );
      },
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (_, __) =>
          const Center(child: Icon(Icons.error_outline, color: Colors.red)),
    );
  }
}
