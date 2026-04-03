import 'package:hive/hive.dart';

part 'scan_record_model.g.dart';

@HiveType(typeId: 0)
class ScanRecordModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String value;

  @HiveField(2)
  final String type;

  @HiveField(3)
  final DateTime timestamp;

  ScanRecordModel({
    required this.id,
    required this.value,
    required this.type,
    required this.timestamp,
  });
}
