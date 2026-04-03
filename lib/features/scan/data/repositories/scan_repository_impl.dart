import 'package:scanner_mobile_app/features/scan/data/datasources/scan_local_datasource.dart';
import 'package:scanner_mobile_app/features/scan/domain/entities/scan_record.dart';
import 'package:scanner_mobile_app/features/scan/domain/repositories/i_scan_repository.dart';

class ScanRepositoryImpl implements IScanRepository {
  const ScanRepositoryImpl(this._datasource);

  final ScanLocalDatasource _datasource;

  @override
  Future<void> saveScan(ScanRecord record) => _datasource.save(record);

  @override
  Future<List<ScanRecord>> getAllScans() async => _datasource.getAll();

  @override
  Future<void> deleteScan(String id) => _datasource.deleteById(id);
}
