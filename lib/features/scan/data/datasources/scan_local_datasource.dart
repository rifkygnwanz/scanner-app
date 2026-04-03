import 'package:hive/hive.dart';
import 'package:scanner_mobile_app/features/scan/data/models/scan_record_model.dart';
import 'package:scanner_mobile_app/features/scan/domain/entities/scan_record.dart';

class ScanLocalDatasource {
  ScanLocalDatasource(this._box);

  final Box<ScanRecordModel> _box;

  Future<void> save(ScanRecord record) async {
    final model = ScanRecordModel(
      id: record.id,
      value: record.value,
      type: record.type,
      timestamp: record.timestamp,
    );
    await _box.put(record.id, model);
  }

  List<ScanRecord> getAll() {
    final records = _box.values
        .map((m) => ScanRecord(
              id: m.id,
              value: m.value,
              type: m.type,
              timestamp: m.timestamp,
            ))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return records;
  }

  Future<void> deleteById(String id) async {
    await _box.delete(id);
  }
}
