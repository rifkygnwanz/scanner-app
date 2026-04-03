import 'package:scanner_mobile_app/features/scan/domain/entities/scan_record.dart';
import 'package:scanner_mobile_app/features/scan/domain/repositories/i_scan_repository.dart';

class GetAllScans {
  const GetAllScans(this._repository);

  final IScanRepository _repository;

  Future<List<ScanRecord>> call() => _repository.getAllScans();
}
