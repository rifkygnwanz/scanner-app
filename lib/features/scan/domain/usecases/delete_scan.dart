import 'package:scanner_mobile_app/features/scan/domain/repositories/i_scan_repository.dart';

class DeleteScan {
  const DeleteScan(this._repository);

  final IScanRepository _repository;

  Future<void> call(String id) => _repository.deleteScan(id);
}
