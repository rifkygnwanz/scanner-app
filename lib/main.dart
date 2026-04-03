import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:scanner_mobile_app/app/app.dart';
import 'package:scanner_mobile_app/features/scan/data/models/scan_record_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(ScanRecordModelAdapter());
  await Hive.openBox<ScanRecordModel>('scans');

  runApp(const ProviderScope(child: App()));
}
