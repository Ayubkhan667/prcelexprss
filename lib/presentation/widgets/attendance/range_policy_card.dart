import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/staff_model.dart';
import '../../../data/models/branch_model.dart';

class RangePolicyCard extends StatelessWidget {
  final StaffModel staff;
  final BranchModel branch;

  const RangePolicyCard({
    super.key,
    required this.staff,
    required this.branch,
  });

  @override
  Widget build(BuildContext context) {
    final employeeRange = staff.allowedLocationRadiusMeters;
    final rangeSource =
        employeeRange == null ? 'Branch default range' : 'Employee fixed range';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primarySurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.radar_outlined, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Assigned Range Rule',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${branch.allowedRadius.toStringAsFixed(0)}m from ${branch.branchName} • $rangeSource',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Daily break limit: ${staff.dailyBreakMinutes} minutes',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
