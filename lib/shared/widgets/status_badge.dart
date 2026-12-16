import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../domain/entities/pipeline_entity.dart';
import '../../domain/entities/deployment_entity.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color backgroundColor;
  final IconData? icon;
  final bool isAnimated;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.backgroundColor,
    this.icon,
    this.isAnimated = false,
  });

  factory StatusBadge.fromPipelineStatus(PipelineStatus status) {
    switch (status) {
      case PipelineStatus.success:
        return const StatusBadge(
          label: 'Success',
          color: AppColors.successLight,
          backgroundColor: AppColors.successBg,
          icon: Icons.check_circle_outline,
        );
      case PipelineStatus.failed:
        return const StatusBadge(
          label: 'Failed',
          color: AppColors.failedLight,
          backgroundColor: AppColors.failedBg,
          icon: Icons.highlight_off,
        );
      case PipelineStatus.running:
        return const StatusBadge(
          label: 'Running',
          color: AppColors.runningLight,
          backgroundColor: AppColors.runningBg,
          icon: Icons.sync,
          isAnimated: true,
        );
      case PipelineStatus.pending:
        return const StatusBadge(
          label: 'Pending',
          color: AppColors.pending,
          backgroundColor: AppColors.pendingBg,
          icon: Icons.hourglass_empty,
        );
      case PipelineStatus.cancelled:
        return const StatusBadge(
          label: 'Cancelled',
          color: AppColors.cancelled,
          backgroundColor: AppColors.cancelledBg,
          icon: Icons.block,
        );
    }
  }

  factory StatusBadge.fromDeploymentStatus(DeploymentStatus status) {
    switch (status) {
      case DeploymentStatus.success:
        return const StatusBadge(
          label: 'Healthy',
          color: AppColors.successLight,
          backgroundColor: AppColors.successBg,
          icon: Icons.check_circle,
        );
      case DeploymentStatus.failed:
        return const StatusBadge(
          label: 'Unhealthy',
          color: AppColors.failedLight,
          backgroundColor: AppColors.failedBg,
          icon: Icons.error_outline,
        );
      case DeploymentStatus.deploying:
        return const StatusBadge(
          label: 'Deploying',
          color: AppColors.deploymentLight,
          backgroundColor: AppColors.deploymentBg,
          icon: Icons.rocket_launch,
          isAnimated: true,
        );
      case DeploymentStatus.rolledBack:
        return const StatusBadge(
          label: 'Rolled Back',
          color: AppColors.cancelled,
          backgroundColor: AppColors.cancelledBg,
          icon: Icons.undo,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isAnimated)
            _PulsingDot(color: color)
          else if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _PulsingDot extends StatefulWidget {
  final Color color;
  const _PulsingDot({required this.color});

  @override
  State<_PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<_PulsingDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: widget.color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
