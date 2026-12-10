// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_day.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class WorkDayModelAdapter extends TypeAdapter<WorkDayModel> {
  @override
  final int typeId = 2;

  @override
  WorkDayModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return WorkDayModel(
      wage: fields[5] as int?,
      jalaliDate: fields[0] as String,
      employerId: fields[1] as int?,
      worked: fields[2] as bool,
      hours: fields[3] as double,
      description: fields[4] as String?,
      workType: fields[6] as String?,
      overtimeHours: fields[7] as double?,
      overtimeWage: fields[8] as int?,
      shiftWage: fields[9] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, WorkDayModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(5)
      ..write(obj.wage)
      ..writeByte(0)
      ..write(obj.jalaliDate)
      ..writeByte(1)
      ..write(obj.employerId)
      ..writeByte(2)
      ..write(obj.worked)
      ..writeByte(3)
      ..write(obj.hours)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(6)
      ..write(obj.workType)
      ..writeByte(7)
      ..write(obj.overtimeHours)
      ..writeByte(8)
      ..write(obj.overtimeWage)
      ..writeByte(9)
      ..write(obj.shiftWage);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkDayModelAdapter && runtimeType == other.runtimeType && typeId == other.typeId;
}
