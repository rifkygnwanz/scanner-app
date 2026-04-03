import 'package:flutter/material.dart';
import 'package:scanner_mobile_app/core/constants/app_colors.dart';

class ScannerFrame extends StatelessWidget {
  const ScannerFrame({
    required this.size,
    super.key,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _FramePainter()),
    );
  }
}

class _FramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const cornerLength = 28.0;
    const cornerRadius = 16.0;
    const strokeWidth = 3.5;

    final paint = Paint()
      ..color = AppColors.scanFrame
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, cornerLength)
        ..lineTo(0, cornerRadius)
        ..arcToPoint(
          Offset(cornerRadius, 0),
          radius: const Radius.circular(cornerRadius),
        )
        ..lineTo(cornerLength, 0),
      paint,
    );

    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(w - cornerLength, 0)
        ..lineTo(w - cornerRadius, 0)
        ..arcToPoint(
          Offset(w, cornerRadius),
          radius: const Radius.circular(cornerRadius),
        )
        ..lineTo(w, cornerLength),
      paint,
    );

    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, h - cornerLength)
        ..lineTo(0, h - cornerRadius)
        ..arcToPoint(
          Offset(cornerRadius, h),
          radius: const Radius.circular(cornerRadius),
          clockwise: false,
        )
        ..lineTo(cornerLength, h),
      paint,
    );

    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(w - cornerLength, h)
        ..lineTo(w - cornerRadius, h)
        ..arcToPoint(
          Offset(w, h - cornerRadius),
          radius: const Radius.circular(cornerRadius),
          clockwise: false,
        )
        ..lineTo(w, h - cornerLength),
      paint,
    );
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => false;
}
