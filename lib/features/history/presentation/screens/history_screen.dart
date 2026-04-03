import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:scanner_mobile_app/core/constants/app_colors.dart';
import 'package:scanner_mobile_app/core/constants/app_spacing.dart';
import 'package:scanner_mobile_app/core/constants/app_strings.dart';
import 'package:scanner_mobile_app/core/widgets/loading_indicator.dart';
import 'package:scanner_mobile_app/features/history/presentation/widgets/empty_history_view.dart';
import 'package:scanner_mobile_app/features/history/presentation/widgets/history_item_card.dart';
import 'package:scanner_mobile_app/features/scan/domain/entities/scan_record.dart';
import 'package:scanner_mobile_app/features/scan/presentation/providers/scan_provider.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  static const route = '/history';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(historyProvider);
    return ScaffoldMessenger(
      child: Builder(
        builder: (scaffoldContext) => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            title: const Text(AppStrings.historyTitle),
            actions: [
              if (historyAsync.valueOrNull?.isNotEmpty == true)
                TextButton(
                  onPressed: () => _confirmClearAll(scaffoldContext, ref),
                  child: const Text('Clear All'),
                ),
            ],
          ),
          body: historyAsync.when(
            loading: () => const LoadingIndicator(),
            error: (error, _) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.error,
                    size: 48,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    AppStrings.errorGeneric,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () => ref.invalidate(historyProvider),
                    child: const Text(AppStrings.retry),
                  ),
                ],
              ),
            ),
            data: (records) {
              if (records.isEmpty) return const EmptyHistoryView();

              return RefreshIndicator(
                onRefresh: () async => ref.invalidate(historyProvider),
                color: AppColors.primary,
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: records.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final record = records[index];
                    return HistoryItemCard(
                      key: ValueKey(record.id),
                      record: record,
                      onDelete: () =>
                          _deleteWithUndo(scaffoldContext, ref, record),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void _deleteWithUndo(BuildContext context, WidgetRef ref, ScanRecord record) {
    ref.read(historyProvider.notifier).deleteWithUndo(record);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text(AppStrings.historyDeleted),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          margin: const EdgeInsets.all(AppSpacing.md),
          action: SnackBarAction(
            label: AppStrings.historyUndo,
            onPressed: () => ref.read(historyProvider.notifier).cancelDelete(),
          ),
        ),
      );
  }

  void _confirmClearAll(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Delete all scan records? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(historyProvider.notifier).clearAll();
            },
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }
}
