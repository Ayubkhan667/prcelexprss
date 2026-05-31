import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/l10n/app_localizations.dart';

class OfflineQueueCard extends StatelessWidget {
  final int pendingQueueCount;
  final bool isSubmitting;
  final VoidCallback onSync;

  const OfflineQueueCard({
    super.key,
    required this.pendingQueueCount,
    required this.isSubmitting,
    required this.onSync,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_outlined, color: AppColors.warning),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '$pendingQueueCount attendance item(s) offline queue mein hain.',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: isSubmitting ? null : onSync,
            child: Text(context.tr('sync')),
          ),
        ],
      ),
    );
  }
}
