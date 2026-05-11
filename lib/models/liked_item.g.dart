// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'liked_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LikedItemAdapter extends TypeAdapter<LikedItem> {
  @override
  final int typeId = 4;

  @override
  LikedItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LikedItem(
      type: fields[0] as String,
      index: fields[1] as int,
      reference: fields[2] as String,
      full: fields[3] as String,
      savedAt: fields[4] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, LikedItem obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.type)
      ..writeByte(1)
      ..write(obj.index)
      ..writeByte(2)
      ..write(obj.reference)
      ..writeByte(3)
      ..write(obj.full)
      ..writeByte(4)
      ..write(obj.savedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LikedItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
