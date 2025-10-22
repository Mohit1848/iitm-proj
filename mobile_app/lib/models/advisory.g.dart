// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'advisory.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AdvisoryAdapter extends TypeAdapter<Advisory> {
  @override
  final int typeId = 1;

  @override
  Advisory read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Advisory(
      fieldId: fields[0] as String,
      timestamp: fields[1] as DateTime,
      priority: fields[2] as String,
      actions: (fields[3] as List).cast<String>(),
      reasons: (fields[4] as List).cast<String>(),
      fusedScore: fields[5] as double,
      isRead: fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Advisory obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.fieldId)
      ..writeByte(1)
      ..write(obj.timestamp)
      ..writeByte(2)
      ..write(obj.priority)
      ..writeByte(3)
      ..write(obj.actions)
      ..writeByte(4)
      ..write(obj.reasons)
      ..writeByte(5)
      ..write(obj.fusedScore)
      ..writeByte(6)
      ..write(obj.isRead);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdvisoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
