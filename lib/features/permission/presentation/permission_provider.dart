import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionNotifier extends AsyncNotifier<PermissionStatus> {
  @override
  Future<PermissionStatus> build() async {
    return Permission.camera.status;
  }

  Future<void> request() async {
    state = const AsyncValue.loading();
    final status = await Permission.camera.request();
    state = AsyncValue.data(status);
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }
}

final permissionProvider =
    AsyncNotifierProvider<PermissionNotifier, PermissionStatus>(
  PermissionNotifier.new,
);
