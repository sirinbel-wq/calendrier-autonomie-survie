import 'package:hive/hive.dart';

part 'day_note.g.dart';

@HiveType(typeId: 0)
class DayNote extends HiveObject {
  @HiveField(0)
  DateTime date;

  @HiveField(1)
  String note;

  DayNote({
    required this.date,
    required this.note,
  });
}
