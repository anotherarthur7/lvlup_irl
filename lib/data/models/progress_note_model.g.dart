// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'progress_note_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProgressNoteModelAdapter extends TypeAdapter<ProgressNoteModel> {
  @override
  final int typeId = 3;

  @override
  ProgressNoteModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProgressNoteModel(
      id: fields[0] as String,
      activityId: fields[1] as String,
      text: fields[2] as String,
      createdAt: fields[3] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, ProgressNoteModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.activityId)
      ..writeByte(2)
      ..write(obj.text)
      ..writeByte(3)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProgressNoteModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
