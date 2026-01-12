// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sensor_log.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SensorLogAdapter extends TypeAdapter<SensorLog> {
  @override
  final int typeId = 0;

  @override
  SensorLog read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SensorLog(
      timestamp: fields[0] as DateTime,
      voltageR: fields[1] as double,
      currentR: fields[2] as double,
      voltageY: fields[3] as double,
      currentY: fields[4] as double,
      voltageB: fields[5] as double,
      currentB: fields[6] as double,
      powerR: fields[7] as double,
      powerY: fields[8] as double,
      powerB: fields[9] as double,
      statusR: fields[10] as String,
      statusY: fields[11] as String,
      statusB: fields[12] as String,
    );
  }

  @override
  void write(BinaryWriter writer, SensorLog obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.timestamp)
      ..writeByte(1)
      ..write(obj.voltageR)
      ..writeByte(2)
      ..write(obj.currentR)
      ..writeByte(3)
      ..write(obj.voltageY)
      ..writeByte(4)
      ..write(obj.currentY)
      ..writeByte(5)
      ..write(obj.voltageB)
      ..writeByte(6)
      ..write(obj.currentB)
      ..writeByte(7)
      ..write(obj.powerR)
      ..writeByte(8)
      ..write(obj.powerY)
      ..writeByte(9)
      ..write(obj.powerB)
      ..writeByte(10)
      ..write(obj.statusR)
      ..writeByte(11)
      ..write(obj.statusY)
      ..writeByte(12)
      ..write(obj.statusB);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SensorLogAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
