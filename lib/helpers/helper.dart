import 'dart:math';

import '../models/index.dart';

class Helper {
  const Helper._();

  static List<CategoryMdl> generateRandomCategories(int length) {
    final random = Random();

    return List.generate(length, (_) {
      final randomThreeCode = List.generate(
        3,
        (_) => String.fromCharCode(random.nextInt(25) + 65),
      ).join();

      return CategoryMdl(name: randomThreeCode);
    });
  }

  static List<ItemMdl> generateRandomItems(
    List<CategoryMdl> categories,
    int itemsPerCategory,
  ) {
    final items = <ItemMdl>[];

    for (final category in categories) {
      for (var i = 0; i < itemsPerCategory; i++) {
        items.add(
          ItemMdl(categoryId: category.id, name: '${category.name}-$i'),
        );
      }
    }

    return items;
  }

  static Map<String, List<ItemMdl>> groupItemsByCategory(List<ItemMdl> items) {
    final itemByCategory = <String, List<ItemMdl>>{};

    for (final item in items) {
      final categoryId = item.categoryId;
      if (itemByCategory[categoryId] == null) {
        itemByCategory[categoryId] = [];
      }
      itemByCategory[categoryId]!.add(item);
    }

    return itemByCategory;
  }
}
