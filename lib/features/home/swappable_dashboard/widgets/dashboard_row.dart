import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/dashboard_controller.dart';
import 'dashboard_slot.dart';
import 'resize_dialog.dart';
import '../models/items.dart';

class DashboardRow extends ConsumerWidget {
  final String rowId;
  final List<SlotData> slots;
  final double availableWidth;
  final bool isLocked;
  final int cellsPerRow;
  final String? draggingItemId;
  final Function(String) onDragStarted;
  final VoidCallback onDragEnded;

  const DashboardRow({
    super.key,
    required this.rowId,
    required this.slots, // These are just the persistent slots
    required this.availableWidth,
    required this.isLocked,
    this.cellsPerRow = 4,
    required this.draggingItemId,
    required this.onDragStarted,
    required this.onDragEnded,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const double gap = 8.0;

    // Helper to calculate cell sizes
    final smallWidth = (availableWidth - (cellsPerRow - 1) * gap) / cellsPerRow;
    final mediumWidth = smallWidth * 2 + gap;
    final largeWidth = smallWidth * 4 + gap * 3;
    final cellHeight = smallWidth * 1.3;

    // Calculate how many cells are occupied in this row
    int occupiedCells = 0;
    for (final slot in slots) {
      occupiedCells += slot.size == SlotSize.small
          ? 1
          : slot.size == SlotSize.medium
          ? 2
          : 4;
    }

    // Calculate how many empty small slots we can add
    final emptyCells = cellsPerRow - occupiedCells;
    final emptySlots = <SlotData>[];
    for (int i = 0; i < emptyCells; i++) {
      emptySlots.add(
        SlotData(id: 'empty_${rowId}_$i', size: SlotSize.small, itemId: null),
      );
    }

    // Combine actual slots with empty fill slots
    final allSlots = [...slots, ...emptySlots];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16.0),
      child: SizedBox(
        width: availableWidth,
        height: cellHeight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            for (int i = 0; i < allSlots.length; i++) ...[
              if (i > 0) const SizedBox(width: gap),
              DashboardSlot(
                rowId: rowId,
                slot: allSlots[i],
                isLocked: isLocked,
                isDragging: draggingItemId != null,
                draggingItemId: draggingItemId,
                width: allSlots[i].size == SlotSize.small
                    ? smallWidth
                    : allSlots[i].size == SlotSize.medium
                    ? mediumWidth
                    : largeWidth,
                height: cellHeight,
                onResize: () => _showResizeDialog(context, ref, allSlots[i]),
                onDragStarted: onDragStarted,
                onDragEnded: onDragEnded,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showResizeDialog(BuildContext context, WidgetRef ref, SlotData slot) {
    final dashboard = ref.read(dashboardProvider);

    final rowData = dashboard.rows.firstWhere((r) => r.rowId == rowId);

    // We need to pass the *full* list of slots (persistent + empty) to correctly calculate available space?
    // Actually, available sizes logic depends on *other* slots in the row.
    // Logic from original file:

    // Find the item if this slot has one
    final item = slot.itemId != null
        ? dashboard.items.firstWhere(
            (it) => it.id == slot.itemId,
            orElse: () => ItemData(
              id: 'temp',
              size: SlotSize.small,
              color: Colors.grey,
              label: 'Temp',
            ),
          )
        : null;

    // Calculate available sizes based on row space
    final List<SlotSize> availableSizes = [];

    // Count occupied cells by OTHER slots
    int occupiedCellsByOthers = 0;
    for (var s in rowData.slots) {
      if (s.id != slot.id) {
        // This `slot.id` might be a placeholder ID ('empty_...')?
        // If it's a placeholder, it's NOT in `rowData.slots` yet!
        // So if we are resizing a placeholder, `rowData.slots` contains only the REAL slots.
        // Wait, `SlotData slot` passed here comes from `allSlots` which includes placeholders.
        // If `slot` is placeholder, it is NOT in `rowData.slots`.
        occupiedCellsByOthers += s.size == SlotSize.small
            ? 1
            : s.size == SlotSize.medium
            ? 2
            : 4;
      } else {
        // It IS in `rowData.slots` (it's a real slot), so we ignore ITs size to see what's available if we remove it/resize it.
        // Effectively we sum all OTHER slots.
      }
    }

    // If `slot` is a placeholder, `rowData.slots` contains all persistent slots, none of which are `slot`.
    // So `occupiedCellsByOthers` is just the sum of all persistent slots.

    // Check which sizes fit
    // Available space = cellsPerRow - occupiedCellsByOthers
    final remainingSpace = cellsPerRow - occupiedCellsByOthers;

    if (remainingSpace >= 1) availableSizes.add(SlotSize.small);
    if (remainingSpace >= 2) {
      // Check content requirements
      final requiresMediumOrLarger =
          item?.type == DashboardWidgetType.recentTransactions;
      if (!requiresMediumOrLarger || true) {
        // Logic from original
        availableSizes.add(SlotSize.medium);
      }
    }
    if (remainingSpace >= 4) {
      availableSizes.add(SlotSize.large);
    }

    // Remove current size from options?
    availableSizes.remove(slot.size);

    if (availableSizes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No other sizes available for this position'),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => ResizeWidgetDialog(
        availableSizes: availableSizes,
        currentSize: slot.size,
        item: item,
        onSelected: (newSize) {
          Navigator.pop(ctx);
          final isPlaceholder = slot.id.startsWith('empty_');
          if (isPlaceholder) {
            ref
                .read(dashboardProvider.notifier)
                .cyclePlaceholderSize(rowId, slot.id, newSize);
          } else {
            ref
                .read(dashboardProvider.notifier)
                .cycleSlotSize(rowId, slot.id, targetSize: newSize);
          }
        },
      ),
    );
  }
}
