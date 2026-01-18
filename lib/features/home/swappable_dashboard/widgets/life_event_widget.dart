import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../financial_events/providers/financial_events_provider.dart';
import '../../../financial_events/models/financial_event.dart';
import '../models/items.dart';
import 'dashboard_widget_container.dart';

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
