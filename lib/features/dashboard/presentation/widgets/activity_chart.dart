import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/devops_card.dart';

class ActivityChart extends StatelessWidget {
  const ActivityChart({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Simulated 7-day activity metrics (days, total runs, success runs)
    final days = [
      {'day': 'Mon', 'total': 8, 'success': 7},
      {'day': 'Tue', 'total': 14, 'success': 13},
      {'day': 'Wed', 'total': 18, 'success': 15},
      {'day': 'Thu', 'total': 12, 'success': 10},
      {'day': 'Fri', 'total': 22, 'success': 21},
      {'day': 'Sat', 'total': 6, 'success': 6},
      {'day': 'Sun', 'total': 11, 'success': 9},
    ];

    const maxRuns = 24.0;

    return DevOpsCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Pipeline Activity',
                style: TextStyle(
                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                children: [
                  _Legend(color: AppColors.successLight, label: 'Success'),
                  const SizedBox(width: 12),
                  _Legend(color: AppColors.failedLight, label: 'Failed'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 140,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((data) {
                final total = (data['total'] as int).toDouble();
                final success = (data['success'] as int).toDouble();
                final failed = total - success;

                final successHeight = (success / maxRuns) * 75;
                final failedHeight = (failed / maxRuns) * 75;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      total.toInt().toString(),
                      style: TextStyle(
                        fontSize: 10,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        // Background track
                        Container(
                          width: 18,
                          height: 75,
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF21262D) : const Color(0xFFE2E8F0),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        // Success bar
                        Container(
                          width: 18,
                          height: successHeight,
                          decoration: BoxDecoration(
                            color: AppColors.successLight,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        // Failed bar stacked on top if any
                        if (failed > 0)
                          Positioned(
                            bottom: successHeight,
                            child: Container(
                              width: 18,
                              height: failedHeight,
                              decoration: const BoxDecoration(
                                color: AppColors.failedLight,
                                borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data['day'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
