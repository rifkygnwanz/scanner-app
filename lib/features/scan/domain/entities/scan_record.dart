import 'package:flutter/foundation.dart';

@immutable
class ScanRecord {
  final String id;
  final String value;
  final String type;
  final DateTime timestamp;

  const ScanRecord({
    required this.id,
    required this.value,
    required this.type,
    required this.timestamp,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScanRecord &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'ScanRecord(id: $id, type: $type, value: ${value.length > 40 ? '${value.substring(0, 40)}…' : value})';
}
