// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_state.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NotificationStateAdapter extends TypeAdapter<NotificationState> {
  @override
  final int typeId = 3;

  @override
  NotificationState read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NotificationState(
      quoteIndex: fields[0] as int,
      verseEnIndex: fields[1] as int,
      verseTaIndex: fields[2] as int,
      patternStep: fields[3] as int,
      notifEnabled: fields[4] as bool,
      contentType: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, NotificationState obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.quoteIndex)
      ..writeByte(1)
      ..write(obj.verseEnIndex)
      ..writeByte(2)
      ..write(obj.verseTaIndex)
      ..writeByte(3)
      ..write(obj.patternStep)
      ..writeByte(4)
      ..write(obj.notifEnabled)
      ..writeByte(5)
      ..write(obj.contentType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationStateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
