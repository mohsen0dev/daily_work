// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  @override
  final int typeId = 4;

  @override
  SettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SettingsModel(
      isDaily: fields[0] as bool,
      dailyWage: fields[1] as int,
      hourlyWage: fields[2] as int,
      isDarkMode: fields[3] as bool,
      defaultEmployerId: fields[4] as int?,
      nightWage: fields[5] as int?,
      halfDayWage: fields[6] as int?,
      overtimeHourlyRate: fields[7] as int?,
      fullDayHours: fields[8] as double?,
      halfDayHours: fields[9] as double?,
      nightHours: fields[10] as double?,
    );
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.isDaily)
      ..writeByte(1)
      ..write(obj.dailyWage)
      ..writeByte(2)
      ..write(obj.hourlyWage)
      ..writeByte(3)
      ..write(obj.isDarkMode)
      ..writeByte(4)
      ..write(obj.defaultEmployerId)
      ..writeByte(5)
      ..write(obj.nightWage)
      ..writeByte(6)
      ..write(obj.halfDayWage)
      ..writeByte(7)
      ..write(obj.overtimeHourlyRate)
      ..writeByte(8)
      ..write(obj.fullDayHours)
      ..writeByte(9)
      ..write(obj.halfDayHours)
      ..writeByte(10)
      ..write(obj.nightHours);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsModelAdapter && runtimeType == other.runtimeType && typeId == other.typeId;
}
