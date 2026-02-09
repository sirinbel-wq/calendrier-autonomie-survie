// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'personal_task.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PersonalTaskAdapter extends TypeAdapter<PersonalTask> {
  @override
  final int typeId = 3;

  @override
  PersonalTask read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PersonalTask(
      title: fields[0] as String,
      category: fields[1] as String,
      completed: fields[2] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, PersonalTask obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.category)
      ..writeByte(2)
      ..write(obj.completed);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PersonalTaskAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
