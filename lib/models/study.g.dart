// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'study.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StudyAdapter extends TypeAdapter<Study> {
  @override
  final int typeId = 1;

  @override
  Study read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Study(
      id: fields[0] as String,
      date: fields[1] as DateTime,
      durationMinutes: fields[2] as int,
      area: fields[3] as String,
      what: fields[4] as String?,
      insight: fields[5] as String?,
      createdAt: fields[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Study obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.date)
      ..writeByte(2)
      ..write(obj.durationMinutes)
      ..writeByte(3)
      ..write(obj.area)
      ..writeByte(4)
      ..write(obj.what)
      ..writeByte(5)
      ..write(obj.insight)
      ..writeByte(6)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
