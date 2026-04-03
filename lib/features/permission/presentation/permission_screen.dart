import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:scanner_mobile_app/core/constants/app_colors.dart';
import 'package:scanner_mobile_app/core/constants/app_spacing.dart';
import 'package:scanner_mobile_app/core/constants/app_strings.dart';
import 'package:scanner_mobile_app/core/widgets/app_button.dart';
import 'package:scanner_mobile_app/core/widgets/loading_indicator.dart';
import 'package:scanner_mobile_app/features/permission/presentation/permission_provider.dart';

class PermissionScreen extends ConsumerWidget {
  const PermissionScreen({super.key});

  static const route = '/permission';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final permissionAsync = ref.watch(permissionProvider);

    ref.listen<AsyncValue<PermissionStatus>>(permissionProvider, (previous, next) {
      next.whenData((status) {
        if (status.isGranted && context.mounted) {
          context.go('/scan');
        }
      });
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: permissionAsync.when(
            loading: () => const LoadingIndicator(),
            error: (error, stack) => _PermissionContent(
              isPermanentlyDenied: false,
              onAllow: () => ref.read(permissionProvider.notifier).request(),
              onSettings: () =>
                  ref.read(permissionProvider.notifier).openSettings(),
            ),
            data: (status) => _PermissionContent(
              isPermanentlyDenied: status.isPermanentlyDenied,
              onAllow: () => ref.read(permissionProvider.notifier).request(),
              onSettings: () =>
                  ref.read(permissionProvider.notifier).openSettings(),
            ),
          ),
        ),
      ),
    );
  }
}

class _PermissionContent extends StatelessWidget {
  const _PermissionContent({
    required this.isPermanentlyDenied,
    required this.onAllow,
    required this.onSettings,
  });

  final bool isPermanentlyDenied;
  final VoidCallback onAllow;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        _CameraIllustration(),
        const SizedBox(height: AppSpacing.xl),
        Text(
          isPermanentlyDenied
              ? AppStrings.permissionDeniedTitle
              : AppStrings.permissionTitle,
          style: textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.onBackground,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          isPermanentlyDenied
              ? AppStrings.permissionPermanentlyDeniedSubtitle
              : AppStrings.permissionSubtitle,
          style: textTheme.bodyMedium?.copyWith(
            color: AppColors.textSecondary,
            height: 1.6,
          ),
          textAlign: TextAlign.center,
        ),
        const Spacer(),
        if (!isPermanentlyDenied)
          AppButton(
            label: AppStrings.permissionAllow,
            onPressed: onAllow,
            icon: Icons.camera_alt_outlined,
          )
        else
          AppButton(
            label: AppStrings.permissionOpenSettings,
            onPressed: onSettings,
            icon: Icons.settings_outlined,
          ),
        const SizedBox(height: AppSpacing.md),
        if (!isPermanentlyDenied)
          AppButton(
            label: AppStrings.permissionOpenSettings,
            onPressed: onSettings,
            variant: AppButtonVariant.ghost,
            icon: Icons.settings_outlined,
          ),
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }
}

class _CameraIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      height: 140,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        shape: BoxShape.circle,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
          ),
          Icon(
            Icons.camera_alt_rounded,
            size: 56,
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
