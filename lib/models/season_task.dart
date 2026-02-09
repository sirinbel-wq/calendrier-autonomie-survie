import 'package:hive/hive.dart';
import 'recipe.dart';

part 'season_task.g.dart';

@HiveType(typeId: 1)
class SeasonTask extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String description;

  @HiveField(2)
  String season;

  @HiveField(3)
  String? category;

  @HiveField(4)
  late HiveList<Recipe> recipes;

  @HiveField(5)
  int? difficulty; // 1-5

  @HiveField(6)
  String? duration; // "1-2h", "1 jour", etc.

  @HiveField(7)
  List<String>? tags; // ["plantation", "semis", "récolte", etc.]

  @HiveField(8)
  String? tips; // Conseils pratiques détaillés

  @HiveField(9)
  List<String>? resources; // Liens vers ressources, livres, etc.

  @HiveField(10)
  String? icon; // Emoji ou code icône

  @HiveField(11)
  int? priority; // 1-5, pour trier les tâches importantes

  @HiveField(12)
  List<String>? relatedTasks; // IDs des tâches connexes

  SeasonTask({
    required this.title,
    required this.description,
    required this.season,
    this.category,
    this.difficulty,
    this.duration,
    this.tags,
    this.tips,
    this.resources,
    this.icon,
    this.priority,
    this.relatedTasks,
  });
}
