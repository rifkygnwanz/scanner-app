import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:scanner_mobile_app/core/constants/app_spacing.dart';
import 'package:scanner_mobile_app/core/constants/app_strings.dart';
import 'package:scanner_mobile_app/features/scan/domain/entities/scan_record.dart';
import 'package:scanner_mobile_app/features/scan/presentation/providers/scan_provider.dart';
import 'package:scanner_mobile_app/features/scan/presentation/widgets/scan_line.dart';
import 'package:scanner_mobile_app/features/scan/presentation/widgets/scan_result_sheet.dart';
import 'package:scanner_mobile_app/features/scan/presentation/widgets/scanner_controls.dart';
import 'package:scanner_mobile_app/features/scan/presentation/widgets/scanner_frame.dart';
import 'package:scanner_mobile_app/features/scan/presentation/widgets/scanner_overlay.dart';
import 'package:scanner_mobile_app/core/widgets/rate_us_dialog.dart';

class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  static const route = '/scan';

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  late final AppLifecycleListener _lifecycleListener;
  double _zoomLevel = 0.0;
  bool _resultSheetOpen = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _lifecycleListener = AppLifecycleListener(
      onResume: _resumeCamera,
      onInactive: _pauseCamera,
      onPause: _pauseCamera,
      onHide: _pauseCamera,
    );
  }

  void _resumeCamera() {
    if (!_resultSheetOpen) {
      ref.read(mobileScannerControllerProvider).start();
    }
  }

  void _pauseCamera() {
    ref.read(mobileScannerControllerProvider).stop();
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }

  void _showResultSheet(ScanRecord record) {
    if (_resultSheetOpen) return;
    _resultSheetOpen = true;
    _pauseCamera();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ScanResultSheet(
        record: record,
        onClose: () => Navigator.of(ctx).pop(),
      ),
    ).whenComplete(_closeResultSheet);
  }

  void _closeResultSheet() {
    if (!_resultSheetOpen) return;
    _resultSheetOpen = false;
    ref.read(scanProvider.notifier).clearResult();
    ref.read(mobileScannerControllerProvider).start();
  }

  void _onGalleryResult(BarcodeCapture? capture) {
    if (capture == null || capture.barcodes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(AppStrings.scanNoResult),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          margin: const EdgeInsets.all(AppSpacing.md),
        ),
      );
      return;
    }
    ref.read(scanProvider.notifier).onBarcodeDetected(capture);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ScanState>(scanProvider, (previous, next) {
      if (next.pendingResult != null && previous?.pendingResult == null) {
        _showResultSheet(next.pendingResult!);
      }
    });

    final controller = ref.watch(mobileScannerControllerProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final frameSize = screenWidth * 0.72;
    final screenHeight = MediaQuery.of(context).size.height;

    final verticalCenter = screenHeight / 2;
    final scanFrameRect = Rect.fromCenter(
      center: Offset(screenWidth / 2, verticalCenter - 40),
      width: frameSize,
      height: frameSize,
    );

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Camera feed
          MobileScanner(
            controller: controller,
            onDetect: (capture) =>
                ref.read(scanProvider.notifier).onBarcodeDetected(capture),
            errorBuilder: (context, error, child) =>
                _CameraErrorView(onRetry: () => controller.start()),
          ),

          // Dark overlay with cutout
          ScannerOverlay(scanFrameRect: scanFrameRect),

          // Corner brackets
          Positioned(
            left: scanFrameRect.left,
            top: scanFrameRect.top,
            child: ScannerFrame(size: frameSize),
          ),

          // Animated scan line (clipped to frame)
          Positioned(
            left: scanFrameRect.left,
            top: scanFrameRect.top,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ScanLine(frameSize: frameSize),
            ),
          ),

          // Top bar: title + history button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => showRateUsDialog(context),
                    behavior: HitTestBehavior.opaque,
                    child: Text(
                      AppStrings.scanTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const Spacer(),
                  _TopBarButton(
                    icon: Icons.history_rounded,
                    tooltip: AppStrings.historyTitle,
                    onTap: () => context.push('/history'),
                  ),
                ],
              ),
            ),
          ),

          // Hint text below frame
          Positioned(
            top: scanFrameRect.bottom + AppSpacing.lg,
            left: 0,
            right: 0,
            child: const Text(
              AppStrings.scanHint,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),

          // Vertical zoom slider (right of frame)
          Positioned(
            right: (screenWidth - scanFrameRect.right) / 2 - 20,
            top: scanFrameRect.top,
            height: frameSize,
            child: ZoomSlider(
              value: _zoomLevel,
              onChanged: (value) {
                setState(() => _zoomLevel = value);
                controller.setZoomScale(value);
              },
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + AppSpacing.xl,
            left: 0,
            right: 0,
            child: ScannerControls(
              controller: controller,
              onGalleryResult: _onGalleryResult,
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBarButton extends StatelessWidget {
  const _TopBarButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
        ),
        child: Tooltip(
          message: tooltip,
          child: Icon(icon, color: Colors.white, size: AppSpacing.iconMd),
        ),
      ),
    );
  }
}

class _CameraErrorView extends StatelessWidget {
  const _CameraErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.videocam_off_rounded,
            color: Colors.white54,
            size: 64,
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            AppStrings.scanCameraError,
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white38),
            ),
            onPressed: onRetry,
            child: const Text(AppStrings.scanCameraErrorAction),
          ),
        ],
      ),
    );
  }
}
