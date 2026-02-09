import 'package:hive_flutter/hive_flutter.dart';
import '../models/day_note.dart';
import '../models/season_task.dart';
import '../models/personal_task.dart';
import '../models/recipe.dart';

class StorageService {
  static Box<DayNote> get dayNotesBox => Hive.box<DayNote>('daynotesbox');
  static Box<SeasonTask> get seasonTasksBox => Hive.box<SeasonTask>('season_tasks');
  static Box<PersonalTask> get personalTasksBox => Hive.box<PersonalTask>('personaltasksbox');
  static Box<Recipe> get recipesBox => Hive.box<Recipe>('recipesbox');

  static List<DayNote> getDayNotes() => dayNotesBox.values.toList();

  static List<SeasonTask> getSeasonTasks(String season) =>
      seasonTasksBox.values.where((task) => task.season == season).toList();

  static List<PersonalTask> getPersonalTasks() => personalTasksBox.values.toList();

  static List<Recipe> getRecipes({String? season}) {
    if (season == null) return recipesBox.values.toList();
    return recipesBox.values.where((r) => r.season == season).toList();
  }
}
