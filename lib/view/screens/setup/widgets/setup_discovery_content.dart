import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_text_style.dart';
import '../../../../provider/controllers/setup_controller.dart';

class SetupDiscoveryContent extends StatelessWidget {
  const SetupDiscoveryContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SetupController>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenHorizontal),
      child: Column(
        children: [
          const Spacer(flex: 2),
          const Text(
            'Finding your router',
            style: AppTextStyle.heading2,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Scanning common access addresses on your network.',
            style: AppTextStyle.bodyMedium.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          _DiscoveryCard(
            isComplete: controller.discoveryComplete,
            statusText: controller.discoveryStatus,
          ),
          const Spacer(flex: 3),
        ],
      ),
    );
  }
}

class _DiscoveryCard extends StatefulWidget {
  final bool isComplete;
  final String statusText;

  const _DiscoveryCard({required this.isComplete, required this.statusText});

  @override
  State<_DiscoveryCard> createState() => _DiscoveryCardState();
}

class _DiscoveryCardState extends State<_DiscoveryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              return SizedBox(
                width: 120,
                height: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    ...List.generate(3, (i) {
                      return Transform.rotate(
                        angle: _animController.value * 2 * pi + (i * 2.09),
                        child: CustomPaint(
                          size: const Size(120, 120),
                          painter: _ArcPainter(
                            progress: 0.3 + (i * 0.1),
                            color: AppColors.primary.withValues(alpha: 0.3 - (i * 0.08)),
                          ),
                        ),
                      );
                    }),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        widget.isComplete ? Icons.check : Icons.wifi_find,
                        size: 28,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          if (widget.isComplete)
            const Text(
              'Router Found!',
              style: AppTextStyle.label,
            )
          else
            Text(
              widget.statusText,
              style: AppTextStyle.bodySmall.copyWith(color: AppColors.textSecondary),
            ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double progress;
  final Color color;

  _ArcPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromLTWH(4, 4, size.width - 8, size.height - 8);
    canvas.drawArc(rect, 0, 2 * pi * progress, false, paint);
  }

  @override
  bool shouldRepaint(covariant _ArcPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
