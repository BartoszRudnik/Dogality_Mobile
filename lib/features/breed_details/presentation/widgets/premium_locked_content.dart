import 'dart:ui';

import 'package:dogality/features/breed_details/presentation/widgets/blurry_line.dart';
import 'package:dogality/features/breed_details/presentation/widgets/feature_icon.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class PremiumLockedContent extends StatelessWidget {
  const PremiumLockedContent({
    required this.breedName,
    required this.onUnlockTap,
    super.key,
    this.isUnlocked = false,
  });

  final String breedName;
  final VoidCallback onUnlockTap;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final borderColor = isDark ? Colors.grey[800]! : Colors.grey[200]!;
    final shadowColor = AppColors.primary.withValues(alpha: 0.1);
    final textColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.textLightPrimary;
    final subTextColor = isDark
        ? AppColors.textDarkSecondary
        : AppColors.textLightSecondary;

    final fadeColor = cardBg;

    if (isUnlocked) {
      return Container(
        padding: const EdgeInsets.all(16),
        color: AppColors.primary.withValues(alpha: 0.15),
        child: Center(
          child: Text(
            '✅ Full Report Unlocked!',
            style: theme.textTheme.labelLarge?.copyWith(
              color: isDark ? AppColors.primary : AppColors.secondary,
            ),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: shadowColor,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            const Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BlurryLine(width: 200, height: 24),
                  SizedBox(height: 16),
                  BlurryLine(width: double.infinity),
                  SizedBox(height: 8),
                  BlurryLine(width: double.infinity),
                  SizedBox(height: 8),
                  BlurryLine(width: 250),
                  SizedBox(height: 32),
                  Row(
                    children: [
                      FeatureIcon(
                        icon: Icons.health_and_safety,
                        label: 'Health Risks',
                      ),
                      SizedBox(width: 16),
                      FeatureIcon(
                        icon: Icons.psychology,
                        label: 'Training Plan',
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  BlurryLine(width: double.infinity),
                ],
              ),
            ),
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                child: Container(
                  color: fadeColor.withValues(
                    alpha: 0.1,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      fadeColor.withValues(alpha: 0.4),
                      fadeColor.withValues(alpha: 0.95),
                    ],
                    stops: const [0.0, 0.6],
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.secondary,
                      ),
                      child: const Icon(
                        Icons.lock_outline_rounded,
                        color: AppColors.primary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Unlock Full $breedName Report',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        'Get a personalized adoption blueprint: Training plan, hidden health costs & personality deep-dive.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: subTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 220,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: onUnlockTap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              r'Get it for $2.99',
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward, size: 18),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'One-time payment. Yours forever.',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: subTextColor.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
