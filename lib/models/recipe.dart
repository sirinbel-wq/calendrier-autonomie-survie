import 'package:hive/hive.dart';

part 'recipe.g.dart';

@HiveType(typeId: 2)
class Recipe extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String category;

  @HiveField(2)
  String content;

  @HiveField(3)
  String? season;

  Recipe({
    required this.title,
    required this.category,
    required this.content,
    this.season,
  });
}
