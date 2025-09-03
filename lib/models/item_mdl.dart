import 'package:uuid/uuid.dart';

class ItemMdl {
  final String id;
  final String categoryId;
  final String name;

  ItemMdl({required this.categoryId, required this.name})
    : id = const Uuid().v4();
}
