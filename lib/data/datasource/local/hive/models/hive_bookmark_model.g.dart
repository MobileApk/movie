// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'hive_bookmark_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class HiveBookmarkModelAdapter extends TypeAdapter<HiveBookmarkModel> {
  @override
  final int typeId = 1;

  @override
  HiveBookmarkModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HiveBookmarkModel(
      movieId: fields[0] as int,
      bookmarkedAt: fields[1] as DateTime?,
      note: fields[2] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, HiveBookmarkModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.movieId)
      ..writeByte(1)
      ..write(obj.bookmarkedAt)
      ..writeByte(2)
      ..write(obj.note);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HiveBookmarkModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
