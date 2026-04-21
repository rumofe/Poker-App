// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backlog_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BacklogItemAdapter extends TypeAdapter<BacklogItem> {
  @override
  final int typeId = 2;

  @override
  BacklogItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return BacklogItem(
      id: fields[0] as String,
      text: fields[1] as String,
      area: fields[2] as String,
      priority: fields[3] as String,
      done: fields[4] as bool,
      createdAt: fields[5] as DateTime,
      doneAt: fields[6] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, BacklogItem obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.text)
      ..writeByte(2)
      ..write(obj.area)
      ..writeByte(3)
      ..write(obj.priority)
      ..writeByte(4)
      ..write(obj.done)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.doneAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BacklogItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
