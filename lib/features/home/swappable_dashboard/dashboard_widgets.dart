import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../banking/banking_provider.dart';
import '../../financial_events/providers/financial_events_provider.dart';
import '../../financial_events/models/financial_event.dart';
import 'items.dart';

// --- Base Container ---
class DashboardWidgetContainer extends StatelessWidget {
  final Widget child;
  final String title;
  final VoidCallback? onTap;
  final Color color;
  final bool showHeader;

  const DashboardWidgetContainer({
    super.key,
    required this.child,
    required this.title,
    required this.color,
    this.onTap,
    this.showHeader = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.withOpacity(0.1)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showHeader) ...[
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[700],
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ... (AccountWidget and LifeEventWidget remain same)

// --- Configurable Quick Link Widget ---
class QuickLinkWidget extends StatelessWidget {
  final ItemData item;
  final VoidCallback? onTap;
  const QuickLinkWidget({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    final serviceType = item.config['serviceType'] ?? 'chat';

    // Map service types to icons and labels
    final serviceConfig = _getServiceConfig(serviceType);

    // Quick Links don't show the standard header
    return DashboardWidgetContainer(
      onTap: onTap,
      title: 'Quick Link',
      color: item.color,
      showHeader: false, // Hide header as per request
      child: Center(
        child: serviceType == 'freeze'
            ? _FreezeCardContent(color: item.color)
            : _ServiceButton(
                icon: serviceConfig['icon'] as IconData,
                label: serviceConfig['label'] as String,
              ),
      ),
    );
  }

  Map<String, dynamic> _getServiceConfig(String serviceType) {
    switch (serviceType) {
      case 'chat':
        return {'icon': Icons.chat_bubble_outline, 'label': 'Chat'};
      case 'freeze':
        return {'icon': Icons.ac_unit, 'label': 'Freeze'};
      case 'branch':
        return {'icon': Icons.location_on_outlined, 'label': 'Branch'};
      case 'statement':
        return {'icon': Icons.description_outlined, 'label': 'Statements'};
      case 'transfer':
        return {'icon': Icons.swap_horiz, 'label': 'Transfer'};
      case 'budget':
        return {'icon': Icons.pie_chart_outline, 'label': 'Budget'};
      default:
        return {'icon': Icons.help_outline, 'label': 'Service'};
    }
  }
}

class _FreezeCardContent extends StatefulWidget {
  final Color color;
  const _FreezeCardContent({required this.color});

  @override
  State<_FreezeCardContent> createState() => _FreezeCardContentState();
}

class _FreezeCardContentState extends State<_FreezeCardContent> {
  bool isFrozen = false;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Card Visual
              Container(
                width: 24, // Smaller from 28
                height: 15, // Smaller from 18
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: widget.color, width: 1),
                ),
                child: Center(
                  child: Icon(Icons.credit_card, size: 8, color: widget.color),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2), // Changed from 6
          Text(
            'Freeze',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 10, // Smaller from 11
              color: Colors.grey[800],
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 1), // Smaller from 2
          SizedBox(
            height: 16, // Smaller from 18
            child: Transform.scale(
              scale: 0.45, // Smaller from 0.5
              child: Switch.adaptive(
                value: isFrozen,
                activeColor: widget.color,
                onChanged: (val) => setState(() => isFrozen = val),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ServiceButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8), // Reduced from 10
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 20,
            color: Theme.of(context).primaryColor,
          ), // Reduced from 22
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ), // Reduced from 11
        ),
      ],
    );
  }
}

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

// --- Configurable Life Event Widget ---
class LifeEventWidget extends ConsumerWidget {
  final ItemData item;
  final VoidCallback? onTap;
  const LifeEventWidget({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventId = item.config['eventId'];
    final eventsAsync = ref.watch(financialEventsProvider);

    return eventsAsync.when(
      data: (events) {
        // Find the specific event, or null if not found
        FinancialEvent? event;
        try {
          event = events.firstWhere((e) => e.id == eventId);
        } catch (_) {
          event = null;
        }

        // Fallback: If not found, use first available event if list not empty
        if (event == null && events.isNotEmpty) {
          event = events.first;
        }

        if (event == null) {
          return DashboardWidgetContainer(
            onTap: onTap,
            title: 'Up Next',
            color: item.color,
            child: const Center(
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'Goal not found\nCreate goals in Products',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ),
            ),
          );
        }

        // Calculate todo progress
        final totalTodos = event.selectedTodos.length;
        final completedTodos = event.selectedTodos
            .where((t) => t.isCompleted)
            .length;
        final daysUntil = event.date.difference(DateTime.now()).inDays;

        return DashboardWidgetContainer(
          onTap: onTap,
          title: 'Up Next',
          color: item.color,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  event.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12, // Slightly smaller
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (item.size != SlotSize.small) const SizedBox(height: 2),
                if (daysUntil >= 0)
                  Text(
                    daysUntil == 0 ? 'Today!' : '$daysUntil days away',
                    style: TextStyle(
                      fontSize: 11,
                      color: daysUntil == 0
                          ? Theme.of(context).primaryColor
                          : Colors.grey[600],
                      fontWeight: daysUntil == 0
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                // Only show progress for medium/large widgets to avoid overflow
                if (item.size != SlotSize.small && totalTodos > 0) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: completedTodos / totalTodos,
                          backgroundColor: Colors.grey[300],
                          color: item.color,
                          minHeight: 2, // Thinner
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$completedTodos/$totalTodos',
                        style: TextStyle(fontSize: 9, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
      loading: () => DashboardWidgetContainer(
        onTap: onTap,
        title: 'Up Next',
        color: item.color,
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, s) => DashboardWidgetContainer(
        onTap: onTap,
        title: 'Up Next',
        color: item.color,
        child: Center(child: Text('Error: $e')),
      ),
    );
  }
}
