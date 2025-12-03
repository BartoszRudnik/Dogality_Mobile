import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class BlurryLine extends StatelessWidget {
  const BlurryLine({
    required this.width,
    super.key,
    this.height = 16,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final color = isDark
        ? AppColors.surfaceDark.withValues(
            alpha: 0.5,
          )
        : Colors.grey.withValues(
            alpha: 0.2,
          );

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
  }
}
