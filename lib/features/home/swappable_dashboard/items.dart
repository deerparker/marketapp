import 'dart:ui';

enum SlotSize { large, medium, small }

class SlotConfig {
  final double width;
  final double height;
  const SlotConfig(this.width, this.height);
}

class ItemData {
  final String id;
  SlotSize size;
  Color color;
  String label;
  ItemData({
    required this.id,
    required this.size,
    required this.color,
    required this.label,
  });
}

class SlotData {
  final String id;
  final SlotSize size;
  String? itemId; // null for empty slot
  SlotData({required this.id, required this.size, this.itemId});
}
