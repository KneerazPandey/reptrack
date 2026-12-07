// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_split.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SplitDayAdapter extends TypeAdapter<SplitDay> {
  @override
  final int typeId = 3;

  @override
  SplitDay read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SplitDay(
      id: fields[0] as String,
      name: fields[1] as String,
      exerciseIds: (fields[2] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, SplitDay obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.exerciseIds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SplitDayAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SplitAdapter extends TypeAdapter<Split> {
  @override
  final int typeId = 1;

  @override
  Split read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Split(
      id: fields[0] as String,
      name: fields[1] as String,
      days: (fields[2] as List).cast<SplitDay>(),
      isActive: fields[3] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Split obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.days)
      ..writeByte(3)
      ..write(obj.isActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SplitAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
