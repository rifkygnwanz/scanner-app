import 'package:flutter/material.dart';
import 'package:scanner_mobile_app/core/constants/app_colors.dart';

class ScannerOverlay extends StatelessWidget {
  const ScannerOverlay({
    required this.scanFrameRect,
    super.key,
  });

  final Rect scanFrameRect;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _OverlayPainter(scanFrameRect),
      child: const SizedBox.expand(),
    );
  }
}

class _OverlayPainter extends CustomPainter {
  const _OverlayPainter(this.scanRect);

  final Rect scanRect;

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()..color = AppColors.overlayDark;

    final path = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(
        RRect.fromRectAndRadius(scanRect, const Radius.circular(16)),
      );

    canvas.drawPath(path, overlayPaint);
  }

  @override
  bool shouldRepaint(_OverlayPainter oldDelegate) =>
      oldDelegate.scanRect != scanRect;
}
