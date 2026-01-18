import 'dart:math' as math;

import 'package:customer_app/features/home/swappable_dashboard/items.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class SwappableDashboard extends ConsumerStatefulWidget {
  /// HomeScreen is the default screen when the user is authenticated
  /// Holds no [state], only UI.
  const SwappableDashboard({super.key});

  @override
  ConsumerState<SwappableDashboard> createState() => _SwappableDashboardState();
}

class _SwappableDashboardState extends ConsumerState<SwappableDashboard> {
  late List<ItemData> items;
  late List<RowData> rows;
  bool _locked = true;
  final int cellsPerRow = 4; // Configurable, minimum 4
  Offset? _lastTapDownPosition;

  @override
  void initState() {
    super.initState();
    // We'll set the initial colors in build, based on theme, so use dummy colors here
    items = [];
    rows = [
      RowData(
        rowId: UniqueKey().toString(),
        slots: [SlotData(id: 'slot1', size: SlotSize.large, itemId: 'large')],
      ),
      RowData(
        rowId: UniqueKey().toString(),
        slots: [
          SlotData(id: 'slot2', size: SlotSize.medium, itemId: 'medium1'),
          SlotData(id: 'slot3', size: SlotSize.medium, itemId: 'medium2'),
        ],
      ),
      RowData(
        rowId: UniqueKey().toString(),
        slots: [
          SlotData(id: 'slot4', size: SlotSize.medium),
          SlotData(id: 'slot5', size: SlotSize.small, itemId: 'small1'),
          SlotData(id: 'slot6', size: SlotSize.small, itemId: 'small3'),
        ],
      ),
      RowData(
        rowId: UniqueKey().toString(),
        slots: [
          SlotData(id: 'slot7', size: SlotSize.small, itemId: 'small4'),
          SlotData(id: 'slot8', size: SlotSize.small),
          SlotData(id: 'slot9', size: SlotSize.small),
          SlotData(id: 'slot10', size: SlotSize.small),
        ],
      ),
    ];
    _loadDashboardConfig();
  }

  Future<void> _saveDashboardConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final config = {
      'items': items
          .map(
            (e) => {
              'id': e.id,
              'size': e.size.toString(),
              'color': e.color.value,
              'label': e.label,
            },
          )
          .toList(),
      'rows': rows
          .map(
            (r) => {
              'rowId': r.rowId,
              'slots': r.slots
                  .map(
                    (s) => {
                      'id': s.id,
                      'size': s.size.toString(),
                      'itemId': s.itemId,
                    },
                  )
                  .toList(),
            },
          )
          .toList(),
    };
    await prefs.setString('swappable_dashboard_config', jsonEncode(config));
  }

  Future<void> _loadDashboardConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString('swappable_dashboard_config');
    if (jsonStr == null) return;
    try {
      final config = jsonDecode(jsonStr);
      final loadedItems = (config['items'] as List)
          .map(
            (e) => ItemData(
              id: e['id'],
              size: SlotSize.values.firstWhere(
                (s) => s.toString() == e['size'],
              ),
              color: Color(e['color']),
              label: e['label'],
            ),
          )
          .toList();
      final loadedRows = (config['rows'] as List)
          .map(
            (r) => RowData(
              rowId: r['rowId'],
              slots: (r['slots'] as List)
                  .map(
                    (s) => SlotData(
                      id: s['id'],
                      size: SlotSize.values.firstWhere(
                        (sz) => sz.toString() == s['size'],
                      ),
                      itemId: s['itemId'],
                    ),
                  )
                  .toList(),
            ),
          )
          .toList();
      setState(() {
        items = loadedItems;
        rows = loadedRows;
      });
    } catch (e) {
      // ignore error, fallback to default
    }
  }

  void _saveConfigOnChange() {
    // Call this after any setState that changes items/rows
    _saveDashboardConfig();
  }

  // Helper to generate a color from theme
  Color _itemColorFromIndex(BuildContext context, int index) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final secondary = theme.colorScheme.secondary;
    // Alternate between primary and secondary, with different opacities
    if (index % 4 == 0) return primary.withOpacity(0.85);
    if (index % 4 == 1) return secondary.withOpacity(0.85);
    if (index % 4 == 2) return primary.withOpacity(0.65);
    return secondary.withOpacity(0.65);
  }

  void _ensureInitialItems(BuildContext context) {
    if (items.isNotEmpty) return;
    items = [
      ItemData(
        id: 'large',
        size: SlotSize.large,
        color: _itemColorFromIndex(context, 0),
        label: 'Large',
      ),
      ItemData(
        id: 'medium1',
        size: SlotSize.medium,
        color: _itemColorFromIndex(context, 1),
        label: 'Medium 1',
      ),
      ItemData(
        id: 'medium2',
        size: SlotSize.medium,
        color: _itemColorFromIndex(context, 2),
        label: 'Medium 2',
      ),
      ItemData(
        id: 'small1',
        size: SlotSize.small,
        color: _itemColorFromIndex(context, 3),
        label: 'Small 1',
      ),
      ItemData(
        id: 'small3',
        size: SlotSize.small,
        color: _itemColorFromIndex(context, 4),
        label: 'Small 3',
      ),
      ItemData(
        id: 'small4',
        size: SlotSize.small,
        color: _itemColorFromIndex(context, 5),
        label: 'Small 4',
      ),
    ];
  }

  bool _willDestroyItems(List<SlotData> row, int cellIndex, SlotSize newSize) {
    // TODO: Implement logic to check if resizing will destroy items (merging cells with items)
    // For now, always return true if merging would affect more than one cell
    // (Stub: always warn if changing size)
    return true;
  }

  void _changeCellSize(
    List<SlotData> row,
    int cellIndex,
    SlotSize newSize,
    int rowIndex,
  ) {
    int sizeFactor(SlotSize s) => s == SlotSize.large
        ? 4
        : s == SlotSize.medium
        ? 2
        : 1;
    int needed = sizeFactor(newSize);
    int left = cellIndex, right = cellIndex;
    int covered = sizeFactor(row[cellIndex].size);
    while (covered < needed && (right + 1 < row.length || left - 1 >= 0)) {
      if (right + 1 < row.length) {
        right++;
        covered += sizeFactor(row[right].size);
      } else if (left - 1 >= 0) {
        left--;
        covered += sizeFactor(row[left].size);
      } else {
        break;
      }
    }
    // Special case: splitting a large cell
    if (row[cellIndex].size == SlotSize.large && newSize != SlotSize.large) {
      List<SlotData> newRow = [];
      for (int i = 0; i < left; i++) newRow.add(row[i]);
      if (newSize == SlotSize.medium) {
        // Replace with two mediums
        newRow.add(
          SlotData(
            id: row[cellIndex].id,
            size: SlotSize.medium,
            itemId: row[cellIndex].itemId,
          ),
        );
        newRow.add(SlotData(id: UniqueKey().toString(), size: SlotSize.medium));
      } else if (newSize == SlotSize.small) {
        // Replace with four smalls
        for (int j = 0; j < 4; j++) {
          newRow.add(
            SlotData(
              id: UniqueKey().toString(),
              size: SlotSize.small,
              itemId: (j == 0) ? row[cellIndex].itemId : null,
            ),
          );
        }
      }
      for (int i = right + 1; i < row.length; i++) newRow.add(row[i]);
      // Fill with empty smalls if short
      int totalUnits = newRow.fold(0, (sum, c) => sum + sizeFactor(c.size));
      while (totalUnits < cellsPerRow) {
        newRow.add(SlotData(id: UniqueKey().toString(), size: SlotSize.small));
        totalUnits++;
      }
      // Trim if too long
      while (totalUnits > cellsPerRow && newRow.isNotEmpty) {
        final removed = newRow.removeLast();
        if (removed.itemId != null)
          items.removeWhere((it) => it.id == removed.itemId);
        totalUnits -= sizeFactor(removed.size);
      }
      setState(() {
        rows[rowIndex] = RowData(rowId: rows[rowIndex].rowId, slots: newRow);
      });
      _saveConfigOnChange();
      return;
    }
    // Special case: splitting a medium cell to small
    if (row[cellIndex].size == SlotSize.medium && newSize == SlotSize.small) {
      List<SlotData> newRow = [];
      for (int i = 0; i < left; i++) newRow.add(row[i]);
      newRow.add(
        SlotData(
          id: UniqueKey().toString(),
          size: SlotSize.small,
          itemId: row[cellIndex].itemId,
        ),
      );
      newRow.add(SlotData(id: UniqueKey().toString(), size: SlotSize.small));
      for (int i = right + 1; i < row.length; i++) newRow.add(row[i]);
      // Fill with empty smalls if short
      int totalUnits = newRow.fold(0, (sum, c) => sum + sizeFactor(c.size));
      while (totalUnits < cellsPerRow) {
        newRow.add(SlotData(id: UniqueKey().toString(), size: SlotSize.small));
        totalUnits++;
      }
      // Trim if too long
      while (totalUnits > cellsPerRow && newRow.isNotEmpty) {
        final removed = newRow.removeLast();
        if (removed.itemId != null)
          items.removeWhere((it) => it.id == removed.itemId);
        totalUnits -= sizeFactor(removed.size);
      }
      setState(() {
        rows[rowIndex] = RowData(rowId: rows[rowIndex].rowId, slots: newRow);
      });
      _saveConfigOnChange();
      return;
    }
    for (int i = left; i <= right; i++) {
      if (i != cellIndex && row[i].itemId != null) {
        items.removeWhere((it) => it.id == row[i].itemId);
      }
    }
    List<SlotData> newRow = [];
    for (int i = 0; i < left; i++) newRow.add(row[i]);
    if (newSize == SlotSize.small) {
      int totalSmall = 0;
      for (int i = left; i <= right; i++) totalSmall += sizeFactor(row[i].size);
      for (int j = 0; j < totalSmall; j++) {
        newRow.add(
          SlotData(
            id: UniqueKey().toString(),
            size: SlotSize.small,
            itemId: (j == 0) ? row[cellIndex].itemId : null,
          ),
        );
      }
    } else {
      newRow.add(
        SlotData(
          id: row[cellIndex].id,
          size: newSize,
          itemId: row[cellIndex].itemId,
        ),
      );
    }
    for (int i = right + 1; i < row.length; i++) newRow.add(row[i]);
    // Fill with empty smalls if short
    int totalUnits = newRow.fold(0, (sum, c) => sum + sizeFactor(c.size));
    while (totalUnits < cellsPerRow) {
      newRow.add(SlotData(id: UniqueKey().toString(), size: SlotSize.small));
      totalUnits++;
    }
    // Trim if too long
    while (totalUnits > cellsPerRow && newRow.isNotEmpty) {
      final removed = newRow.removeLast();
      if (removed.itemId != null)
        items.removeWhere((it) => it.id == removed.itemId);
      totalUnits -= sizeFactor(removed.size);
    }
    setState(() {
      rows[rowIndex] = RowData(rowId: rows[rowIndex].rowId, slots: newRow);
    });
    _saveConfigOnChange();
  }

  @override
  Widget build(BuildContext context) {
    _ensureInitialItems(context);
    const double outerPadding = 16.0;

    final availableWidth = MediaQuery.of(context).size.width - outerPadding;

    return Scaffold(
      appBar: AppBar(
        // title: const Text('Dashboard'),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,

        actions: [
          IconButton(
            icon: Icon(_locked ? Icons.lock : Icons.lock_open),
            tooltip: _locked ? 'Unlock' : 'Lock',
            onPressed: () {
              setState(() {
                _locked = !_locked;
                if (_locked) {
                  // Remove rows with no placed containers
                  rows = rows
                      .where(
                        (row) => row.slots.any((slot) => slot.itemId != null),
                      )
                      .toList();
                }
              });
              _saveConfigOnChange();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          shrinkWrap: true,
          slivers: [
            SliverList(
              delegate: SliverChildListDelegate([
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 48),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 48, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          'No rows. Tap below to add one.',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (int rowIndex = 0; rowIndex < rows.length; rowIndex++)
                    _locked
                        ? _buildRow(
                            context,
                            rows[rowIndex].slots,
                            rowIndex,
                            availableWidth,
                          )
                        : Dismissible(
                            key: ValueKey(rows[rowIndex].rowId),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              color: Colors.red[300],
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                            onDismissed: (_) {
                              setState(() {
                                // Remove items in the row
                                for (final slot in rows[rowIndex].slots) {
                                  if (slot.itemId != null) {
                                    items.removeWhere(
                                      (it) => it.id == slot.itemId,
                                    );
                                  }
                                }
                                rows.removeAt(rowIndex);
                              });
                              _saveConfigOnChange();
                            },
                            child: _buildRow(
                              context,
                              rows[rowIndex].slots,
                              rowIndex,
                              availableWidth,
                            ),
                          ),
                // Add row button (only if unlocked)
                if (!_locked)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.grey[400]!, width: 1.2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        backgroundColor: Colors.transparent,
                        foregroundColor: Colors.grey[700],
                        elevation: 0,
                      ),
                      onPressed: () {
                        setState(() {
                          rows.add(
                            RowData(
                              rowId: UniqueKey().toString(),
                              slots: [
                                SlotData(
                                  id: UniqueKey().toString(),
                                  size: SlotSize.medium,
                                ),
                                SlotData(
                                  id: UniqueKey().toString(),
                                  size: SlotSize.medium,
                                ),
                              ],
                            ),
                          );
                        });
                        _saveConfigOnChange();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.add, size: 20),
                            SizedBox(width: 6),
                            Text(
                              'Add Row',
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(
    BuildContext context,
    List<SlotData> row,
    int rowIndex,
    double availableWidth,
  ) {
    const double gap = 8.0;
    int sizeFactor(SlotSize s) => s == SlotSize.large
        ? 4
        : s == SlotSize.medium
        ? 2
        : 1;
    // Pad the row with empty smalls until the sum of size factors is exactly cellsPerRow
    int totalUnits = row.fold(0, (sum, c) => sum + sizeFactor(c.size));
    List<SlotData> paddedRow = List.from(row);
    while (totalUnits < cellsPerRow) {
      paddedRow.add(SlotData(id: UniqueKey().toString(), size: SlotSize.small));
      totalUnits++;
    }
    // If for some reason totalUnits > cellsPerRow, trim from the end
    while (totalUnits > cellsPerRow && paddedRow.isNotEmpty) {
      final removed = paddedRow.removeLast();
      totalUnits -= sizeFactor(removed.size);
    }
    final smallWidth = (availableWidth - (cellsPerRow - 1) * gap) / cellsPerRow;
    final mediumWidth = smallWidth * 2 + gap;
    final largeWidth = smallWidth * 4 + gap * 3;
    final cellHeight = smallWidth;
    // final slotConfigs = {
    //   SlotSize.large: SlotConfig(smallWidth * 4, cellHeight),
    //   SlotSize.medium: SlotConfig(smallWidth * 2, cellHeight),
    //   SlotSize.small: SlotConfig(smallWidth, cellHeight),
    // };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: availableWidth,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            for (int i = 0; i < paddedRow.length; i++) ...[
              SizedBox(
                width: paddedRow[i].size == SlotSize.small
                    ? smallWidth
                    : paddedRow[i].size == SlotSize.medium
                    ? mediumWidth
                    : largeWidth,
                height: cellHeight,
                child: GestureDetector(
                  onDoubleTapDown: (details) {
                    _lastTapDownPosition = details.globalPosition;
                  },
                  onDoubleTap: () async {
                    if (_lastTapDownPosition == null) return;
                    final RenderBox overlay =
                        Overlay.of(context).context.findRenderObject()
                            as RenderBox;
                    final position = RelativeRect.fromLTRB(
                      _lastTapDownPosition!.dx,
                      _lastTapDownPosition!.dy,
                      overlay.size.width - _lastTapDownPosition!.dx,
                      overlay.size.height - _lastTapDownPosition!.dy,
                    );
                    // Only show the two other sizes
                    final currentSize = paddedRow[i].size;
                    final otherSizes = SlotSize.values
                        .where((s) => s != currentSize)
                        .toList();
                    final newSize = await showMenu<SlotSize>(
                      context: context,
                      position: position,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 12,
                      items: [
                        if (otherSizes.contains(SlotSize.large))
                          PopupMenuItem(
                            value: SlotSize.large,
                            child: Row(
                              children: [
                                Icon(Icons.crop_16_9, color: Colors.redAccent),
                                SizedBox(width: 12),
                                Text(
                                  'Large',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        if (otherSizes.contains(SlotSize.medium))
                          PopupMenuItem(
                            value: SlotSize.medium,
                            child: Row(
                              children: [
                                Icon(Icons.crop_7_5, color: Colors.blueAccent),
                                SizedBox(width: 12),
                                Text(
                                  'Medium',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        if (otherSizes.contains(SlotSize.small))
                          PopupMenuItem(
                            value: SlotSize.small,
                            child: Row(
                              children: [
                                Icon(Icons.crop_square, color: Colors.green),
                                SizedBox(width: 12),
                                Text(
                                  'Small',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                    if (newSize != null && newSize != paddedRow[i].size) {
                      final willDestroy = _willDestroyItems(row, i, newSize);
                      if (willDestroy) {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Warning'),
                            content: const Text(
                              'Changing the size will destroy one or more items. Continue?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Continue'),
                              ),
                            ],
                          ),
                        );
                        if (confirm != true) return;
                      }
                      setState(() {
                        _changeCellSize(row, i, newSize, rowIndex);
                      });
                    }
                  },
                  child: DragTarget<String>(
                    onWillAccept: (itemId) => true,
                    onAccept: (itemId) {
                      setState(() {
                        final targetItemId = paddedRow[i].itemId;
                        if (targetItemId != null) {
                          // Swap items
                          // Find the dragged item and the target item
                          final draggedItem = items.firstWhere(
                            (it) => it.id == itemId,
                          );
                          final targetItem = items.firstWhere(
                            (it) => it.id == targetItemId,
                          );
                          // Swap their sizes
                          final tempSize = draggedItem.size;
                          draggedItem.size = targetItem.size;
                          targetItem.size = tempSize;
                          // Swap their slot assignments
                          paddedRow[i].itemId = itemId;
                          // Find the slot that had the dragged item
                          for (final r in rows) {
                            for (final slot in r.slots) {
                              if (slot != paddedRow[i] &&
                                  slot.itemId == itemId) {
                                slot.itemId = targetItemId;
                              }
                            }
                          }
                        } else {
                          // Move as before
                          for (final r in rows) {
                            for (final slot in r.slots) {
                              if (slot.itemId == itemId) slot.itemId = null;
                            }
                          }
                          paddedRow[i].itemId = itemId;
                          final item = items.firstWhere(
                            (it) => it.id == itemId,
                          );
                          item.size = paddedRow[i].size;
                        }
                      });
                      _saveConfigOnChange();
                    },
                    builder: (context, candidateData, rejectedData) {
                      final item = paddedRow[i].itemId != null
                          ? items.firstWhere(
                              (it) => it.id == paddedRow[i].itemId,
                            )
                          : null;
                      final isActive = candidateData.isNotEmpty;
                      if (item != null) {
                        return _locked
                            ? AnimatedContainer(
                                duration: const Duration(milliseconds: 500),
                                curve: Curves.easeInOut,
                                width: paddedRow[i].size == SlotSize.small
                                    ? smallWidth
                                    : paddedRow[i].size == SlotSize.medium
                                    ? mediumWidth
                                    : largeWidth,
                                height: cellHeight,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Container(
                                    key: ValueKey(item.id),
                                    color: item.color,
                                    child: Center(
                                      child: Text(
                                        item.label,
                                        style: TextStyle(
                                          fontSize:
                                              paddedRow[i].size ==
                                                  SlotSize.large
                                              ? 32
                                              : paddedRow[i].size ==
                                                    SlotSize.medium
                                              ? 24
                                              : 18,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            : LongPressDraggable<String>(
                                data: item.id,
                                feedback: SizedBox(
                                  width: paddedRow[i].size == SlotSize.small
                                      ? smallWidth
                                      : paddedRow[i].size == SlotSize.medium
                                      ? mediumWidth
                                      : largeWidth,
                                  height: cellHeight,
                                  child: _WobbleFeedback(
                                    color: item.color,
                                    label: item.label,
                                    fontSize:
                                        paddedRow[i].size == SlotSize.large
                                        ? 32
                                        : paddedRow[i].size == SlotSize.medium
                                        ? 24
                                        : 18,
                                    borderRadius: 8,
                                  ),
                                ),
                                childWhenDragging: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey[400]!,
                                      width: 1,
                                      style: BorderStyle.solid,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const SizedBox.expand(),
                                ),
                                child: Stack(
                                  children: [
                                    AnimatedScale(
                                      scale: isActive ? 1.08 : 1.0,
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      curve: Curves.easeInOut,
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 500,
                                        ),
                                        curve: Curves.easeInOut,
                                        width:
                                            paddedRow[i].size == SlotSize.small
                                            ? smallWidth
                                            : paddedRow[i].size ==
                                                  SlotSize.medium
                                            ? mediumWidth
                                            : largeWidth,
                                        height: cellHeight,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          child: Container(
                                            key: ValueKey(item.id),
                                            color: item.color,
                                            child: Center(
                                              child: Text(
                                                item.label,
                                                style: TextStyle(
                                                  fontSize:
                                                      paddedRow[i].size ==
                                                          SlotSize.large
                                                      ? 32
                                                      : paddedRow[i].size ==
                                                            SlotSize.medium
                                                      ? 24
                                                      : 18,
                                                  color: Colors.black,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Minus button (unlocked only)
                                    if (!_locked && item != null)
                                      Positioned(
                                        bottom: 2,
                                        right: 2,
                                        child: SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: IconButton(
                                            padding: EdgeInsets.zero,
                                            icon: Icon(
                                              Icons.remove_circle_outline,
                                              size: 20,
                                              color: Colors.red[400],
                                            ),
                                            tooltip: 'Delete item',
                                            onPressed: () {
                                              setState(() {
                                                items.removeWhere(
                                                  (it) => it.id == item.id,
                                                );
                                                paddedRow[i].itemId = null;
                                              });
                                              _saveConfigOnChange();
                                            },
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                      } else {
                        if (isActive) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.black54,
                                  width: 2,
                                  style: BorderStyle.solid,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: CustomPaint(
                                painter: _DottedBorderPainter(),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          );
                        } else if (_locked) {
                          // When locked, blank cell: no border, no background
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              decoration: const BoxDecoration(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.all(
                                  Radius.circular(8),
                                ),
                              ),
                              child: const SizedBox.expand(),
                            ),
                          );
                        } else {
                          // Editable, empty cell: show + button and minus
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 150),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.grey[400]!,
                                      width: 1,
                                      style: BorderStyle.solid,
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.add,
                                        size: 28,
                                        color: Colors.grey,
                                      ),
                                      tooltip: 'Add item',
                                      onPressed: () {
                                        final newId =
                                            'new_${DateTime.now().millisecondsSinceEpoch}_${math.Random().nextInt(10000)}';
                                        final newLabel =
                                            'New ${items.length + 1}';
                                        final newColor = _itemColorFromIndex(
                                          context,
                                          items.length,
                                        );
                                        final newItem = ItemData(
                                          id: newId,
                                          size: paddedRow[i].size,
                                          color: newColor,
                                          label: newLabel,
                                        );
                                        setState(() {
                                          items.add(newItem);
                                          paddedRow[i].itemId = newId;
                                        });
                                        _saveConfigOnChange();
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              // No minus button for empty cells
                            ],
                          );
                        }
                      }
                    },
                  ),
                ),
              ),
              if (i < paddedRow.length - 1) SizedBox(width: gap),
            ],
          ],
        ),
      ),
    );
  }
}

class _DottedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black54
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    final borderRadius = 8.0;
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));
    _drawDashedRRect(canvas, rrect, paint, dashWidth, dashSpace);
  }

  void _drawDashedRRect(
    Canvas canvas,
    RRect rrect,
    Paint paint,
    double dashWidth,
    double dashSpace,
  ) {
    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics().toList();
    for (final metric in metrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        final extractPath = metric.extractPath(distance, next);
        canvas.drawPath(extractPath, paint);
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WobbleFeedback extends StatefulWidget {
  final Color color;
  final String label;
  final double fontSize;
  final double borderRadius;
  const _WobbleFeedback({
    required this.color,
    required this.label,
    required this.fontSize,
    required this.borderRadius,
  });

  @override
  State<_WobbleFeedback> createState() => _WobbleFeedbackState();
}

class _WobbleFeedbackState extends State<_WobbleFeedback>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        final angle = 0.14 * math.sin(2 * math.pi * t * 2);
        return Transform.rotate(angle: angle, child: child);
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.borderRadius),
        child: Container(
          color: widget.color,
          child: Center(
            child: Text(
              widget.label,
              style: TextStyle(
                fontSize: widget.fontSize,
                color: Colors.black,
                fontWeight: FontWeight.normal,
                decoration: TextDecoration.none,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RowData {
  final String rowId;
  final List<SlotData> slots;
  RowData({required this.rowId, required this.slots});
}
