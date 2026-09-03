import 'dart:async';

import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class ScanningRadarPage extends HookWidget {
  const ScanningRadarPage({super.key, this.messages});

  final List<String>? messages;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final defaultMessages = [
      l10n.quizMatchingHome,
      l10n.quizCheckingActivity,
      l10n.quizFactoringExperience,
      l10n.quizHighlightingTradeoffs,
    ];

    final statusTexts = messages ?? defaultMessages;
    final textIndex = useState(0);

    useInterval(const Duration(milliseconds: 650), () {
      textIndex.value = (textIndex.value + 1) % statusTexts.length;
    });

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 300,
              height: 300,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  for (int i = 0; i < 3; i++)
                    Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary.withValues(
                                alpha: 0.5,
                              ),
                              width: 2,
                            ),
                          ),
                        )
                        .animate(
                          onPlay: (controller) => controller.repeat(),
                        )
                        .scale(
                          begin: const Offset(1, 1),
                          end: const Offset(
                            4,
                            4,
                          ),
                          duration: 2000.ms,
                          delay: (600 * i).ms,
                          curve: Curves.easeOut,
                        )
                        .fadeOut(
                          duration: 2000.ms,
                          delay: (600 * i).ms,
                          curve: Curves.easeOut,
                        ),
                  Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(
                                alpha: 0.4,
                              ),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.pets,
                          color: Colors.white,
                          size: 40,
                        ),
                      )
                      .animate(
                        onPlay: (controller) =>
                            controller.repeat(reverse: true),
                      )
                      .scale(
                        begin: const Offset(1, 1),
                        end: const Offset(
                          1.15,
                          1.15,
                        ),
                        duration: 600.ms,
                        curve: Curves.easeInOut,
                      ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            Text(
              l10n.quizBuildingRecommendation,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: isDark ? AppColors.textDarkPrimary : AppColors.secondary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.5),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  statusTexts[textIndex.value],
                  key: ValueKey<int>(
                    textIndex.value,
                  ),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void useInterval(Duration duration, VoidCallback callback) {
  final savedCallback = useRef(callback)..value = callback;

  useEffect(() {
    final timer = Timer.periodic(duration, (_) => savedCallback.value());
    return timer.cancel;
  }, [duration]);
}
