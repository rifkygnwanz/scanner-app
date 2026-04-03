import 'package:scanner_mobile_app/features/scan/domain/entities/scan_record.dart';

abstract interface class IScanRepository {
  Future<void> saveScan(ScanRecord record);
  Future<List<ScanRecord>> getAllScans();
  Future<void> deleteScan(String id);
}
