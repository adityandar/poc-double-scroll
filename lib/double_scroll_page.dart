import 'package:flutter/material.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import 'helpers/helper.dart';
import 'models/index.dart';

class DoubleScrollPage extends StatefulWidget {
  const DoubleScrollPage({super.key});

  @override
  State<DoubleScrollPage> createState() => _DoubleScrollPageState();
}

class _DoubleScrollPageState extends State<DoubleScrollPage> {
  // datas
  late final List<CategoryMdl> categories;
  late final List<ItemMdl> items;
  late final Map<String, List<ItemMdl>> itemByCategory;
  final Map<String, GlobalKey> categoryKeys = {};
  final activeCategoryIdValueNotifier = ValueNotifier<String>('');

  // UI
  final ScrollController leftScrollController = ScrollController();

  final ItemScrollController rightItemScrollController = ItemScrollController();
  final ItemPositionsListener rightItemPositionsListener =
      ItemPositionsListener.create();

  bool _isProgrammaticRightScroll = false;

  @override
  void initState() {
    super.initState();
    categories = Helper.generateRandomCategories(30);
    items = Helper.generateRandomItems(categories, 7);
    itemByCategory = Helper.groupItemsByCategory(items);
    activeCategoryIdValueNotifier.value = categories.first.id;

    rightItemPositionsListener.itemPositions.addListener(
      _listenToRightItemPositions,
    );
  }

  void _listenToRightItemPositions() {
    if (_isProgrammaticRightScroll) {
      return;
    }

    // Find the smallest visible index (top-most row)
    final positions = rightItemPositionsListener.itemPositions.value;
    if (positions.isEmpty) {
      return;
    }

    final minIndex = positions
        // filter item that is not shown
        // TODO: find best itemLeadingEdge in order to show it nicely
        .where((p) => p.itemLeadingEdge >= 20 || p.itemTrailingEdge > 0)
        // reduce to use the smallest index
        .reduce((a, b) => a.index < b.index ? a : b)
        // That gives you minIndex, the top-most visible row in the right list.
        .index;

    // Find the last header at or before minIndex
    final current = categories[minIndex];

    if (current.id != activeCategoryIdValueNotifier.value) {
      activeCategoryIdValueNotifier.value = current.id;
      // Keep left selection visible
      _ensureLeftVisible(current.id);
    }
  }

  Future<void> _ensureLeftVisible(String categoryId) async {
    final ctx = categoryKeys[categoryId]?.currentContext;
    if (ctx == null) return;
    // alignment 0.3–0.6 keeps it near middle; tweak to taste
    await Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      alignment: 0.5,
    );
  }

  void _scrollRightToCategory(int categoryIndex) async {
    _isProgrammaticRightScroll = true;
    activeCategoryIdValueNotifier.value = categories[categoryIndex].id;
    await rightItemScrollController.scrollTo(
      index: categoryIndex,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: 0, // top
    );
    _isProgrammaticRightScroll = false;
  }

  GlobalKey getCategoryKey(String categoryId) {
    if (!categoryKeys.containsKey(categoryId)) {
      categoryKeys[categoryId] = GlobalKey();
    }

    return categoryKeys[categoryId]!;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            Expanded(
              flex: 11,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                ),
                child: ValueListenableBuilder(
                  valueListenable: activeCategoryIdValueNotifier,
                  builder: (context, activeCategoryId, _) {
                    return ListView.separated(
                      controller: leftScrollController,
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final active = category.id == activeCategoryId;
                        final categoryKey = getCategoryKey(category.id);

                        return Material(
                          key: categoryKey,
                          color: active
                              ? Theme.of(
                                  context,
                                ).colorScheme.primary.withValues(alpha: 0.8)
                              : null,
                          child: ListTile(
                            dense: true,
                            title: Text(
                              category.name,
                              style: TextStyle(
                                fontWeight: active
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: active
                                    ? Theme.of(context).colorScheme.primary
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            onTap: () => _scrollRightToCategory(index),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
            Expanded(
              flex: 19,
              child: ScrollablePositionedList.builder(
                itemCount: categories.length,
                itemScrollController: rightItemScrollController,
                itemPositionsListener: rightItemPositionsListener,
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final itemsByCategory = itemByCategory[category.id] ?? [];

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Text(
                          category.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Divider(),
                      ...itemsByCategory.map(
                        (item) => ListTile(title: Text(item.name), dense: true),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
