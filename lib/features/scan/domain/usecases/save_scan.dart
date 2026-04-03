import 'package:scanner_mobile_app/features/scan/domain/entities/scan_record.dart';
import 'package:scanner_mobile_app/features/scan/domain/repositories/i_scan_repository.dart';

class SaveScan {
  const SaveScan(this._repository);

  final IScanRepository _repository;

  Future<void> call(ScanRecord record) => _repository.saveScan(record);
}
