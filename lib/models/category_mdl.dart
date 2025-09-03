import 'package:uuid/uuid.dart';

class CategoryMdl {
  final String id;
  final String name;

  CategoryMdl({required this.name}) : id = const Uuid().v4();
}
