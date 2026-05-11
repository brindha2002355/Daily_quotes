// lib/models/liked_item.dart
import 'package:hive_flutter/hive_flutter.dart';

part 'liked_item.g.dart';

@HiveType(typeId: 4)
class LikedItem extends HiveObject {
  @HiveField(0)
  String type;

  @HiveField(1)
  int index;

  @HiveField(2)
  String reference;

  @HiveField(3)
  String full;

  @HiveField(4)
  DateTime savedAt;

  LikedItem({
    required this.type,
    required this.index,
    required this.reference,
    required this.full,
    required this.savedAt,
  });
}

class LikeService {
  static const _boxName = 'liked_items';

  static Box<LikedItem> get _box => Hive.box<LikedItem>(_boxName);

  /// Call once in main() after Hive.initFlutter()
  static Future<void> init() async {
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(LikedItemAdapter());
    }
    await Hive.openBox<LikedItem>(_boxName);
  }

  /// Returns all liked items, newest first.
  static List<LikedItem> getAllLiked() {
    final items = _box.values.toList();
    items.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return items;
  }

  /// Returns true if an item with this [type] + [index] is already liked.
  static bool isLiked({required String type, required int index}) {
    return _box.values.any((e) => e.type == type && e.index == index);
  }

  /// Adds the item if not liked; removes it if already liked.
  /// Returns true if the item is now liked, false if it was removed.
  static Future<bool> toggleLike({
    required String type,
    required int index,
    required String reference,
    required String full,
    DateTime? savedAt,
  }) async {
    final existing = _box.values
        .where((e) => e.type == type && e.index == index)
        .toList();

    if (existing.isNotEmpty) {
      // Unlike: delete all matching entries (guards against duplicates)
      for (final item in existing) {
        await item.delete();
      }
      return false;
    } else {
      // Like: save new entry
      await _box.add(LikedItem(
        type: type,
        index: index,
        reference: reference,
        full: full,
        savedAt: savedAt ?? DateTime.now(),
      ));
      return true;
    }
  }

  /// Clears every saved item.
  static Future<void> clearAll() async {
    await _box.clear();
  }
}