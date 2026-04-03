import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:scanner_mobile_app/core/constants/app_colors.dart';
import 'package:scanner_mobile_app/core/constants/app_spacing.dart';
import 'package:scanner_mobile_app/core/constants/app_strings.dart';

/// Shows the rate-us bottom sheet.
/// Automatically directs to Google Play (Android) or App Store (iOS).
Future<void> showRateUsDialog(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => const _RateUsSheet(),
  );
}

class _RateUsSheet extends StatefulWidget {
  const _RateUsSheet();

  @override
  State<_RateUsSheet> createState() => _RateUsSheetState();
}

class _RateUsSheetState extends State<_RateUsSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _starController;
  late final Animation<double> _starScale;

  int _selectedStars = 0;

  @override
  void initState() {
    super.initState();
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _starScale = CurvedAnimation(
      parent: _starController,
      curve: Curves.elasticOut,
    );
    _starController.forward();
  }

  @override
  void dispose() {
    _starController.dispose();
    super.dispose();
  }

  Future<void> _openStore() async {
    final urlStr = Platform.isIOS
        ? AppStrings.rateUsIosUrl
        : AppStrings.rateUsAndroidUrl;
    final uri = Uri.parse(urlStr);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusXl),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: AppSpacing.md),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // App icon
          ScaleTransition(
            scale: _starScale,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withValues(alpha: 0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.qr_code_scanner_rounded,
                color: Colors.white,
                size: 42,
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.lg),

          // Title
          Text(
            AppStrings.rateUsTitle,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.onSurface,
                  letterSpacing: -0.3,
                ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // Subtitle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Text(
              AppStrings.rateUsSubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.6,
                  ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Star rating row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final starIndex = i + 1;
              return GestureDetector(
                onTap: () => setState(() => _selectedStars = starIndex),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) => ScaleTransition(
                    scale: animation,
                    child: child,
                  ),
                  child: Icon(
                    starIndex <= _selectedStars
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    key: ValueKey('$starIndex-${starIndex <= _selectedStars}'),
                    color: starIndex <= _selectedStars
                        ? const Color(0xFFFFC107)
                        : AppColors.textHint,
                    size: 44,
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: AppSpacing.xl),

          // Rate now button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _openStore,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.md,
                  ),
                ),
                icon: Icon(
                  Platform.isIOS
                      ? Icons.apple_rounded
                      : Icons.star_rounded,
                  size: 20,
                ),
                label: Text(AppStrings.rateUsButton),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.sm),

          // Maybe later (ghost)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              AppStrings.rateUsLater,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),

          SizedBox(
            height: MediaQuery.of(context).padding.bottom + AppSpacing.md,
          ),
        ],
      ),
    );
  }
}
