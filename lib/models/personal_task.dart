import 'package:hive/hive.dart';

part 'personal_task.g.dart';

@HiveType(typeId: 3)
class PersonalTask extends HiveObject {
  @HiveField(0)
  final String title;

  @HiveField(1)
  final String category;

  @HiveField(2)
  bool completed;

  PersonalTask({
    required this.title,
    required this.category,
    this.completed = false,
  });
}
