import 'package:flutter/material.dart';
import 'package:scanner_mobile_app/core/constants/app_colors.dart';

class ScanLine extends StatefulWidget {
  const ScanLine({required this.frameSize, super.key});

  final double frameSize;

  @override
  State<ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<ScanLine>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _position;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    _position = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.frameSize,
      height: widget.frameSize,
      child: AnimatedBuilder(
        animation: _position,
        builder: (context, child) {
          return Stack(
            children: [
              Positioned(
                top: _position.value * widget.frameSize - 1.5,
                left: 0,
                right: 0,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.scanLine.withValues(alpha: 0),
                        AppColors.scanLine.withValues(alpha: 0.9),
                        AppColors.scanLine,
                        AppColors.scanLine.withValues(alpha: 0.9),
                        AppColors.scanLine.withValues(alpha: 0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.scanLine.withValues(alpha: 0.6),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
