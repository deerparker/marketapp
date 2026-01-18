import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'items.dart';
import 'dashboard_config.dart';
import 'dashboard_widgets.dart';
import '../../banking/banking_provider.dart';
import '../../financial_events/providers/financial_events_provider.dart';

class DashboardArea extends ConsumerStatefulWidget {
  const DashboardArea({super.key});

  @override
  ConsumerState<DashboardArea> createState() => _DashboardAreaState();
}

class _DashboardAreaState extends ConsumerState<DashboardArea> {
  final int cellsPerRow = 4;
  Offset? _lastTapDownPosition;
  String? _draggingItemId; // Track which item is currently being dragged

  @override
  Widget build(BuildContext context) {
    final dashboardState = ref.watch(dashboardProvider);
    final rows = dashboardState.rows;
    final isLocked = dashboardState.isLocked;

    const double outerPadding = 32.0;
    final availableWidth = MediaQuery.of(context).size.width - outerPadding;

    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.dashboard_customize, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Dashboard is empty.',
              style: TextStyle(color: Colors.grey[600], fontSize: 18),
            ),
            if (!isLocked)
              TextButton.icon(
                onPressed: () => ref.read(dashboardProvider.notifier).addRow(),
                icon: const Icon(Icons.add),
                label: const Text('Add Row'),
              ),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (int rowIndex = 0; rowIndex < rows.length; rowIndex++)
          isLocked
              ? _buildRow(
                  context,
                  rows[rowIndex].rowId,
                  rows[rowIndex].slots,
                  availableWidth,
                  isLocked,
                )
              : Dismissible(
                  key: ValueKey(rows[rowIndex].rowId),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    color: Colors.red[300],
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  onDismissed: (_) {
                    ref.read(dashboardProvider.notifier).removeRow(rowIndex);
                  },
                  child: _buildRow(
                    context,
                    rows[rowIndex].rowId,
                    rows[rowIndex].slots,
                    availableWidth,
                    isLocked,
                  ),
                ),

        if (!isLocked)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: OutlinedButton.icon(
              onPressed: () => ref.read(dashboardProvider.notifier).addRow(),
              icon: const Icon(Icons.add),
              label: const Text('Add Row'),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.grey[400]!),
                foregroundColor: Colors.grey[700],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildRow(
    BuildContext context,
    String rowId,
    List<SlotData> row,
    double availableWidth,
    bool isLocked,
  ) {
    const double gap = 8.0;

    // Helper to calculate cell sizes
    // Large = 4 units, Medium = 2 units, Small = 1 unit
    final smallWidth = (availableWidth - (cellsPerRow - 1) * gap) / cellsPerRow;
    final mediumWidth = smallWidth * 2 + gap;
    final largeWidth = smallWidth * 4 + gap * 3;
    final cellHeight =
        smallWidth *
        1.3; // Increased height to prevent overflows (approx 120px on big phones)

    // Calculate how many cells are occupied in this row
    int occupiedCells = 0;
    for (final slot in row) {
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
    final allSlots = [...row, ...emptySlots];

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
        horizontal: 16.0,
      ), // Added horizontal padding
      child: SizedBox(
        width: availableWidth,
        height: cellHeight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            for (int i = 0; i < allSlots.length; i++) ...[
              if (i > 0) const SizedBox(width: gap),
              SizedBox(
                width: allSlots[i].size == SlotSize.small
                    ? smallWidth
                    : allSlots[i].size == SlotSize.medium
                    ? mediumWidth
                    : largeWidth,
                height: cellHeight,
                child: _buildSlot(
                  context,
                  rowId,
                  allSlots,
                  i,
                  isLocked,
                  smallWidth,
                  mediumWidth,
                  largeWidth,
                  cellHeight,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSlot(
    BuildContext context,
    String rowId,
    List<SlotData> row,
    int index,
    bool isLocked,
    double smallWidth,
    double mediumWidth,
    double largeWidth,
    double cellHeight,
  ) {
    final slot = row[index];
    final item = slot.itemId != null
        ? ref
              .read(dashboardProvider)
              .items
              .firstWhere(
                (it) => it.id == slot.itemId,
                orElse: () => ItemData(
                  id: 'err',
                  size: SlotSize.small,
                  color: Colors.grey,
                  label: 'Error',
                ),
              )
        : null;

    // If item specific widget rendering logic
    Widget itemWidget = const SizedBox();
    if (item != null && item.id != 'err') {
      final onTap = item.onTap ?? () => _handleWidgetTap(item);
      itemWidget = _buildItemWidget(item, onTap: onTap);
    } else if (!isLocked) {
      itemWidget = Center(child: Icon(Icons.add, color: Colors.grey[400]));
    }

    final content = ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: item != null && item.id != 'err'
          ? itemWidget // The widget itself handles decoration
          : Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!, width: 1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: itemWidget,
            ),
    );

    if (isLocked) {
      // In locked mode, just display content
      return content;
    }

    // In unlocked mode, handle interactions (Double tap resize, Drag and Drop)
    return DragTarget<String>(
      onWillAccept: (_) => true,
      onAccept: (droppedItemId) {
        final dashboard = ref.read(dashboardProvider);
        final rowIndex = dashboard.rows.indexWhere((r) => r.rowId == rowId);
        if (rowIndex == -1) return;
        final slotId = row[index].id;

        ref
            .read(dashboardProvider.notifier)
            .moveItem(droppedItemId, rowId, slotId);
      },
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;

        // Only apply wobble if THIS item is being dragged
        Widget displayWidget = content;
        if (_draggingItemId == item?.id) {
          displayWidget = _Wobble(child: content);
        }

        if (isHovered) {
          displayWidget = Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).primaryColor,
                width: 2,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Opacity(opacity: 0.5, child: displayWidget),
          );
        } else if (item == null && !isLocked) {
          // Empty slot placeholder - always tappable
          displayWidget = GestureDetector(
            onTap: () => _showAddItemDialog(context, rowId, slot),
            onDoubleTapDown: (details) =>
                _lastTapDownPosition = details.globalPosition,
            onDoubleTap: () => _showResizeDialog(context, rowId, slot.id),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border.all(color: Colors.grey[200]!, width: 1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add_circle_outline,
                      color: Colors.grey[400],
                      size: 28,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Add Widget',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (item == null) return displayWidget;

        return LongPressDraggable<String>(
          data: item.id,
          onDragStarted: () {
            setState(() => _draggingItemId = item.id);
          },
          onDragEnd: (_) {
            setState(() => _draggingItemId = null);
          },
          onDraggableCanceled: (_, __) {
            setState(() => _draggingItemId = null);
          },
          feedback: Material(
            color: Colors.transparent,
            elevation: 8,
            borderRadius: BorderRadius.circular(16),
            child: Transform.scale(
              scale: 1.05,
              child: Transform.rotate(
                angle: 0.05, // ~2.8 degrees tilt
                child: _Wobble(
                  child: SizedBox(
                    width: slot.size == SlotSize.small
                        ? smallWidth
                        : slot.size == SlotSize.medium
                        ? mediumWidth
                        : largeWidth,
                    height: cellHeight,
                    child: Opacity(opacity: 0.9, child: content),
                  ),
                ),
              ),
            ),
          ),
          childWhenDragging: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey.withOpacity(0.3),
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Interaction Wrapper for Tap/DoubleTap
              // Interaction Wrapper for DoubleTap (Resize)
              GestureDetector(
                onDoubleTapDown: (details) =>
                    _lastTapDownPosition = details.globalPosition,
                onDoubleTap: () => _showResizeDialog(context, rowId, slot.id),
                child: displayWidget,
              ),
              if (!isLocked)
                Positioned(
                  right: -6,
                  top: -6,
                  child: GestureDetector(
                    onTap: () => ref
                        .read(dashboardProvider.notifier)
                        .removeItem(item.id),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 2,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildItemWidget(ItemData item, {VoidCallback? onTap}) {
    // Build the widget
    Widget widget;
    switch (item.type) {
      case DashboardWidgetType.accountBalance:
      case DashboardWidgetType.recentTransactions:
        widget = AccountWidget(item: item, onTap: onTap);
        break;
      case DashboardWidgetType.lifeEvents:
        widget = LifeEventWidget(item: item, onTap: onTap);
        break;
      case DashboardWidgetType.services:
        widget = QuickLinkWidget(item: item, onTap: onTap);
        break;
      default:
        // Fallback generic
        widget = Container(
          color: item.color,
          alignment: Alignment.center,
          child: Text(
            item.label,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
    }

    // Wrap in GestureDetector for interactivity
    // Use custom onTap if provided, otherwise use default behavior
    return widget;
  }

  void _handleWidgetTap(ItemData item) {
    // Default tap handlers based on widget type
    switch (item.type) {
      case DashboardWidgetType.accountBalance:
      case DashboardWidgetType.recentTransactions:
        // TODO: Navigate to account detail screen
        // For now, show a snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account detail screen coming soon'),
            duration: Duration(seconds: 2),
          ),
        );
        break;

      case DashboardWidgetType.lifeEvents:
        // TODO: Navigate to event detail screen
        // For now, show a dialog with event info
        final eventId = item.config['eventId'];
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Life Event'),
            content: Text('Event ID: $eventId\n\nDetail screen coming soon.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        break;

      case DashboardWidgetType.services:
        // Special case: Freeze Card has toggle interaction, don't show dialog
        final serviceType = item.config['serviceType'];
        if (serviceType == 'freeze') {
          return; // Let the toggle handle interaction
        }

        // Show "not active" dialog for other quick links
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Quick Link'),
            content: const Text('This quick link is not active yet.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        break;

      default:
        break;
    }
  }

  void _showResizeDialog(BuildContext context, String rowId, String slotId) {
    final dashboard = ref.read(dashboardProvider);

    // Find the row by ID
    final rowIndex = dashboard.rows.indexWhere((r) => r.rowId == rowId);
    if (rowIndex == -1) return;
    final rowData = dashboard.rows[rowIndex];

    // Re-calculate the full list of slots (actual + empty placeholders)
    int occupiedCellsCount = 0;
    for (final s in rowData.slots) {
      occupiedCellsCount += s.size == SlotSize.small
          ? 1
          : s.size == SlotSize.medium
          ? 2
          : 4;
    }
    final emptyCells = cellsPerRow - occupiedCellsCount;
    final allSlots = [...rowData.slots];
    for (int i = 0; i < emptyCells; i++) {
      allSlots.add(
        SlotData(id: 'empty_${rowId}_$i', size: SlotSize.small, itemId: null),
      );
    }

    final slot = allSlots.firstWhere(
      (s) => s.id == slotId,
      orElse: () => allSlots.first,
    );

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

    // Count occupied cells (Only other slots WITH ITEMIDs count as blocking space)
    int occupiedCells = 0;
    for (var s in rowData.slots) {
      if (s.id != slot.id && s.itemId != null) {
        occupiedCells += s.size == SlotSize.small
            ? 1
            : s.size == SlotSize.medium
            ? 2
            : 4;
      }
    }

    // Check which sizes fit
    if (occupiedCells + 1 <= cellsPerRow) availableSizes.add(SlotSize.small);
    if (occupiedCells + 2 <= cellsPerRow) {
      // Check content requirements only if item exists
      final requiresMediumOrLarger =
          item?.type == DashboardWidgetType.recentTransactions;
      if (!requiresMediumOrLarger || true) {
        availableSizes.add(SlotSize.medium);
      }
    }
    if (occupiedCells + 4 <= cellsPerRow) {
      availableSizes.add(SlotSize.large);
    }

    // Remove current size from options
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
      builder: (ctx) => AlertDialog(
        title: const Text('Resize Widget'),
        contentPadding: const EdgeInsets.all(20),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select new size for this position:',
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ...availableSizes.map((size) {
                  final label = _getSizeLabel(size);
                  final columns = size == SlotSize.small
                      ? 1
                      : size == SlotSize.medium
                      ? 2
                      : 4;

                  return InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      final isPlaceholder = slot.id.startsWith('empty_');
                      if (isPlaceholder) {
                        ref
                            .read(dashboardProvider.notifier)
                            .cyclePlaceholderSize(rowData.rowId, slot.id, size);
                      } else {
                        ref
                            .read(dashboardProvider.notifier)
                            .cycleSlotSize(
                              rowData.rowId,
                              slot.id,
                              targetSize: size,
                            );
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      width: 140,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.grey[300]!,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Visual indicator of size
                          Container(
                            height: 48, // Taller preview area
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            alignment: Alignment.center,
                            child: Row(
                              children: List.generate(4, (i) {
                                return Expanded(
                                  child: Container(
                                    height: 32,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: i < columns
                                          ? (item?.color ??
                                                Theme.of(context).primaryColor)
                                          : Colors.grey[100],
                                      borderRadius: BorderRadius.circular(6),
                                      border: i < columns
                                          ? null
                                          : Border.all(
                                              color: Colors.grey[200]!,
                                              width: 1,
                                            ),
                                    ),
                                    child: i < columns && i == 0
                                        ? const Center(
                                            child: Icon(
                                              Icons.check_circle,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                          )
                                        : null,
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            label,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  String _getSizeLabel(SlotSize size) {
    switch (size) {
      case SlotSize.small:
        return 'Small (1 column)';
      case SlotSize.medium:
        return 'Medium (2 columns)';
      case SlotSize.large:
        return 'Large (full width)';
    }
  }

  void _showAddItemDialog(BuildContext context, String rowId, SlotData slot) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _AddWidgetSheet(
        slotSize: slot.size,
        onAdd: (type, label, color, config) {
          _addNewItem(rowId, slot, type, label, color, config);
          Navigator.pop(ctx);
        },
      ),
    );
  }

  void _addNewItem(
    String rowId,
    SlotData slot,
    DashboardWidgetType type,
    String label,
    Color color,
    Map<String, dynamic> config,
  ) {
    final newItem = ItemData(
      id: UniqueKey().toString(),
      size: slot.size,
      color: color,
      label: label,
      type: type,
      config: config,
    );

    // Update state
    ref.read(dashboardProvider.notifier).addItem(newItem);

    final dashboard = ref.read(dashboardProvider);
    final rowIndex = dashboard.rows.indexWhere((r) => r.rowId == rowId);
    if (rowIndex == -1) return;
    final isPlaceholder = slot.id.startsWith('empty_');

    if (isPlaceholder) {
      // Create a persistent slot from placeholder
      ref
          .read(dashboardProvider.notifier)
          .addPlaceholderToRow(rowId, slot.size, itemId: newItem.id);
    } else {
      // Assign to existing slot
      final rows = ref.read(dashboardProvider).rows;
      final row = rows[rowIndex];
      final newSlots = [...row.slots];
      final idx = newSlots.indexWhere((s) => s.id == slot.id);
      if (idx != -1) {
        newSlots[idx] = SlotData(
          id: slot.id,
          size: slot.size,
          itemId: newItem.id,
        );
        ref.read(dashboardProvider.notifier).updateRowSlots(rowIndex, newSlots);
      }
    }
  }
}

class _Wobble extends StatefulWidget {
  final Widget child;
  const _Wobble({required this.child});

  @override
  State<_Wobble> createState() => _WobbleState();
}

class _WobbleState extends State<_Wobble> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: -0.015,
      end: 0.015,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(turns: _animation, child: widget.child);
  }
}

class _AddWidgetSheet extends ConsumerStatefulWidget {
  final Function(DashboardWidgetType, String, Color, Map<String, dynamic>)
  onAdd;
  final SlotSize slotSize;

  const _AddWidgetSheet({required this.onAdd, required this.slotSize});

  @override
  ConsumerState<_AddWidgetSheet> createState() => _AddWidgetSheetState();
}

class _AddWidgetSheetState extends ConsumerState<_AddWidgetSheet> {
  int _step = 0; // 0: Category, 1: Specific Item, 2: View Type
  String? _selectedCategory;
  Map<String, dynamic>?
  _selectedItemData; // {'id', 'name', 'type', 'accountObject'}

  // Stub data for flow
  final _categories = ['Your products', 'Your goals', 'Quick links'];

  final _serviceItems = [
    {'id': 'chat', 'name': 'Chat Support', 'type': 'service'},
    {'id': 'freeze', 'name': 'Freeze Card', 'type': 'service'},
    {'id': 'branch', 'name': 'Find Branch', 'type': 'service'},
    {'id': 'statement', 'name': 'Statements', 'type': 'service'},
    {'id': 'transfer', 'name': 'Transfer Money', 'type': 'service'},
    {'id': 'budget', 'name': 'Budget Tools', 'type': 'service'},
  ];

  void _onCategorySelected(String category) {
    setState(() {
      _selectedCategory = category;
      _step = 1;
    });
  }

  void _onItemSelected(Map<String, dynamic> item) {
    if (_selectedCategory == 'Quick links') {
      widget.onAdd(
        DashboardWidgetType.services,
        item['name'],
        Colors.purpleAccent,
        {'serviceType': item['id']},
      );
    } else if (_selectedCategory == 'Your goals') {
      widget.onAdd(
        DashboardWidgetType.lifeEvents,
        item['name'],
        Colors.orangeAccent,
        {'eventId': item['id']},
      );
    } else {
      // Banking
      setState(() {
        _selectedItemData = item;
        _step = 2;
      });
    }
  }

  void _onViewTypeSelected(String viewType) {
    widget.onAdd(
      DashboardWidgetType.accountBalance,
      _selectedItemData!['name'],
      Colors.blueAccent,
      {'accountId': _selectedItemData!['id'], 'viewType': viewType},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(16),
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          Row(
            children: [
              if (_step > 0)
                IconButton(
                  onPressed: () => setState(() => _step--),
                  icon: const Icon(Icons.arrow_back),
                ),
              Expanded(
                child: Text(
                  _step == 0
                      ? 'Select Category'
                      : _step == 1
                      ? 'Select Item'
                      : 'Select View',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const Divider(),
          Expanded(child: _buildStepContent()),
        ],
      ),
    );
  }

  Widget _buildStepContent() {
    if (_step == 0) {
      return ListView.builder(
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          return ListTile(
            title: Text(cat),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _onCategorySelected(cat),
          );
        },
      );
    } else if (_step == 1) {
      return _buildItemList();
    } else {
      return _buildViewTypeSelection();
    }
  }

  Widget _buildItemList() {
    if (_selectedCategory == 'Your products') {
      // Fetch REAL accounts (multiple)
      final accountsAsync = ref.watch(accountsProvider);

      return accountsAsync.when(
        data: (accounts) {
          print(
            'DEBUG _AddWidgetSheet: Building list with ${accounts.length} accounts',
          );
          for (var i = 0; i < accounts.length; i++) {
            print(
              'DEBUG _AddWidgetSheet: Account[$i]: id=${accounts[i].id}, name=${accounts[i].name}, balance=${accounts[i].balance}, type=${accounts[i].type}',
            );
          }

          if (accounts.isEmpty) {
            // Empty state - direct to Products screen
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.account_balance,
                      size: 64,
                      color: Colors.grey[300],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No Products Yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Open an account or apply for a product to add them to your dashboard',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            itemCount: accounts.length,
            itemBuilder: (context, index) {
              final account = accounts[index];
              print(
                'DEBUG _AddWidgetSheet: Rendering index=$index, account: id=${account.id}, name=${account.name}',
              );

              final icon = account.type == 'checking'
                  ? Icons.account_balance
                  : account.type == 'savings'
                  ? Icons.savings
                  : Icons.credit_card;

              return ListTile(
                leading: Icon(icon),
                title: Text(account.name),
                subtitle: Text(account.accountNumber),
                trailing: Text(
                  '\$${account.balance.abs().toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: account.balance < 0 ? Colors.red : Colors.green,
                  ),
                ),
                onTap: () => _onItemSelected({
                  'id': account.id,
                  'name': account.name,
                  'type': account.type ?? 'checking',
                }),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      );
    }

    if (_selectedCategory == 'Your goals') {
      final eventsAsync = ref.watch(financialEventsProvider);

      return eventsAsync.when(
        data: (events) {
          if (events.isEmpty) {
            // Empty state - direct to Products screen
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.event, size: 64, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    Text(
                      'No Goals Yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Create a financial goal in the Products section to track them here',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('OK'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            itemCount: events.length,
            itemBuilder: (context, index) {
              final event = events[index];
              final daysUntil = event.date.difference(DateTime.now()).inDays;

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Theme.of(
                    context,
                  ).primaryColor.withOpacity(0.1),
                  child: Icon(
                    Icons.event,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                title: Text(event.title),
                subtitle: Text('$daysUntil days away'),
                onTap: () => _onItemSelected({
                  'id': event.id,
                  'name': event.title,
                  'type': 'event',
                }),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: $e')),
      );
    }

    final items = _serviceItems;

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return ListTile(
          title: Text(item['name'] as String),
          subtitle: Text(item['type'] as String),
          onTap: () => _onItemSelected(item),
        );
      },
    );
  }

  Widget _buildViewTypeSelection() {
    // Filter Logic:
    // If slotSize is Small, disable "Transactions" (requires Medium/Large)
    final canShowTransactions = widget.slotSize != SlotSize.small;

    return ListView(
      children: [
        const Padding(
          padding: EdgeInsets.only(bottom: 8.0),
          child: Text(
            'Select how you want this to look:',
            style: TextStyle(color: Colors.grey),
          ),
        ),

        InkWell(
          onTap: () => _onViewTypeSelected('balance'),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Balance View',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                AbsorbPointer(
                  child: SizedBox(
                    height: 100,
                    width: 180,
                    child: AccountWidget(
                      item: ItemData(
                        id: 'preview_1',
                        size: SlotSize.medium,
                        color: Colors.blueAccent,
                        label: 'Balance',
                        type: DashboardWidgetType.accountBalance,
                        config: {
                          'viewType': 'balance',
                          'accountId':
                              _selectedItemData!['id'], // Use selected account
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(),

        if (!canShowTransactions)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Text(
              'Recent Transactions view requires a medium or large tile.',
              style: TextStyle(
                color: Colors.orange,
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        else
          InkWell(
            onTap: () => _onViewTypeSelected('transactions'),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recent Activity View',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  AbsorbPointer(
                    child: SizedBox(
                      height: 100,
                      width: 320,
                      child: AccountWidget(
                        item: ItemData(
                          id: 'preview_2',
                          size: SlotSize.large,
                          color: Colors.green,
                          label: 'Transactions',
                          type: DashboardWidgetType.recentTransactions,
                          config: {
                            'viewType': 'transactions',
                            'accountId':
                                _selectedItemData!['id'], // Use selected account
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
