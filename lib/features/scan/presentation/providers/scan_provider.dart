import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:scanner_mobile_app/features/scan/data/datasources/scan_local_datasource.dart';
import 'package:scanner_mobile_app/features/scan/data/models/scan_record_model.dart';
import 'package:scanner_mobile_app/features/scan/data/repositories/scan_repository_impl.dart';
import 'package:scanner_mobile_app/features/scan/domain/entities/scan_record.dart';
import 'package:scanner_mobile_app/features/scan/domain/repositories/i_scan_repository.dart';
import 'package:scanner_mobile_app/features/scan/domain/usecases/delete_scan.dart';
import 'package:scanner_mobile_app/features/scan/domain/usecases/get_all_scans.dart';
import 'package:scanner_mobile_app/features/scan/domain/usecases/save_scan.dart';
import 'package:scanner_mobile_app/core/utils/barcode_type_helper.dart';

// ─── Infrastructure Providers ───────────────────────────────────────────────

final scanBoxProvider = Provider<Box<ScanRecordModel>>((ref) {
  return Hive.box<ScanRecordModel>('scans');
});

final scanDatasourceProvider = Provider<ScanLocalDatasource>((ref) {
  return ScanLocalDatasource(ref.watch(scanBoxProvider));
});

final scanRepositoryProvider = Provider<IScanRepository>((ref) {
  return ScanRepositoryImpl(ref.watch(scanDatasourceProvider));
});

final saveScanUsecaseProvider = Provider<SaveScan>((ref) {
  return SaveScan(ref.watch(scanRepositoryProvider));
});

final deleteScanUsecaseProvider = Provider<DeleteScan>((ref) {
  return DeleteScan(ref.watch(scanRepositoryProvider));
});

final getAllScansUsecaseProvider = Provider<GetAllScans>((ref) {
  return GetAllScans(ref.watch(scanRepositoryProvider));
});

// ─── Scanner Controller ──────────────────────────────────────────────────────

final mobileScannerControllerProvider =
    Provider.autoDispose<MobileScannerController>((ref) {
      final controller = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        autoStart: true,
      );
      ref.onDispose(controller.dispose);
      return controller;
    });

// ─── Scan State ──────────────────────────────────────────────────────────────

@immutable
class ScanState {
  final ScanRecord? pendingResult;
  final bool isSaving;

  const ScanState({this.pendingResult, this.isSaving = false});

  ScanState copyWith({
    ScanRecord? pendingResult,
    bool? isSaving,
    bool clearResult = false,
  }) {
    return ScanState(
      pendingResult: clearResult ? null : pendingResult ?? this.pendingResult,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

// ─── Scan Notifier ───────────────────────────────────────────────────────────

class ScanNotifier extends Notifier<ScanState> {
  @override
  ScanState build() => const ScanState();

  DateTime? _lastDetectedAt;

  Future<void> onBarcodeDetected(BarcodeCapture capture) async {
    if (state.pendingResult != null) return;

    final now = DateTime.now();
    if (_lastDetectedAt != null &&
        now.difference(_lastDetectedAt!) < const Duration(milliseconds: 1500)) {
      return;
    }

    final barcode = capture.barcodes.firstOrNull;
    final rawValue = barcode?.rawValue;
    if (rawValue == null || rawValue.isEmpty) return;

    _lastDetectedAt = now;

    final record = ScanRecord(
      id: now.millisecondsSinceEpoch.toString(),
      value: rawValue,
      type: BarcodeTypeHelper.fromValue(rawValue),
      timestamp: now,
    );

    state = state.copyWith(pendingResult: record, isSaving: true);

    await ref.read(saveScanUsecaseProvider).call(record);

    // Notify history to refresh
    ref.invalidate(historyProvider);

    state = state.copyWith(isSaving: false);
  }

  void clearResult() {
    _lastDetectedAt = DateTime.now();
    state = const ScanState();
  }
}

final scanProvider = NotifierProvider<ScanNotifier, ScanState>(
  ScanNotifier.new,
);

// ─── History Provider ─────────────────────────────────────────────────────────

class HistoryNotifier extends AsyncNotifier<List<ScanRecord>> {
  ScanRecord? _pendingDeleteRecord;
  Timer? _pendingDeleteTimer;

  @override
  Future<List<ScanRecord>> build() async {
    ref.onDispose(() => _pendingDeleteTimer?.cancel());
    return ref.read(getAllScansUsecaseProvider).call();
  }

  Future<void> deleteWithUndo(ScanRecord record) async {
    _pendingDeleteTimer?.cancel();
    _pendingDeleteRecord = record;

    final current = state.valueOrNull ?? [];
    state = AsyncData(current.where((r) => r.id != record.id).toList());

    _pendingDeleteTimer = Timer(const Duration(milliseconds: 3200), () async {
      await ref.read(deleteScanUsecaseProvider).call(record.id);
      _pendingDeleteRecord = null;
    });
  }

  /// Cancels a pending Hive deletion and restores the item into state.
  void cancelDelete() {
    _pendingDeleteTimer?.cancel();
    _pendingDeleteTimer = null;
    if (_pendingDeleteRecord == null) return;

    final current = state.valueOrNull ?? [];
    final restored = [...current, _pendingDeleteRecord!]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    state = AsyncData(restored);
    _pendingDeleteRecord = null;
  }

  /// Permanently deletes all records, including any pending-delete record.
  Future<void> clearAll() async {
    _pendingDeleteTimer?.cancel();
    _pendingDeleteTimer = null;

    final allRecords = [...state.valueOrNull ?? [], ?_pendingDeleteRecord];
    _pendingDeleteRecord = null;

    for (final record in allRecords) {
      await ref.read(deleteScanUsecaseProvider).call(record.id);
    }
    state = const AsyncData([]);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

final historyProvider =
    AsyncNotifierProvider<HistoryNotifier, List<ScanRecord>>(
      HistoryNotifier.new,
    );
