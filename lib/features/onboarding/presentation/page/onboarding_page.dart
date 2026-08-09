import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/navigation/app_navigator_key.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/storage_service.dart';
import 'package:dogality/features/onboarding/presentation/helpers/onboarding_item.dart';
import 'package:dogality/features/onboarding/presentation/widget/onboarding_page_content.dart';
import 'package:dogality/features/quiz/presentation/page/quiz_page.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class OnboardingPage extends HookWidget {
  const OnboardingPage({
    required this.seenOnboarding,
    required this.onExploreBreeds,
    super.key,
  });

  final ValueNotifier<bool> seenOnboarding;
  final VoidCallback onExploreBreeds;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const item = OnboardingItem(
      title: 'Find the dog that fits your life',
      description:
          'Answer 13 quick questions about your home, lifestyle, and experience. See your best matches in about 2 minutes.',
      imageUrl:
          'https://images.unsplash.com/photo-1587300003388-59208cc962cb?q=80&w=1000&auto=format&fit=crop',
    );

    useEffect(
      () {
        sl<AnalyticsService>().logOnboardingStarted().ignore();
        sl<AnalyticsService>()
            .logOnboardingStepViewed(stepId: 'welcome')
            .ignore();
        return null;
      },
      const [],
    );

    Future<void> finishOnboarding({required String destination}) async {
      await sl<StorageService>().setOnboardingSeen();
      sl<AnalyticsService>()
          .logOnboardingCompleted(destination: destination)
          .ignore();
      seenOnboarding.value = true;
    }

    Future<void> startQuiz() async {
      await finishOnboarding(destination: 'quiz');

      WidgetsBinding.instance.addPostFrameCallback((_) {
        appNavigatorKey.currentState
            ?.push<void>(
              MaterialPageRoute(
                builder: (_) => const QuizPage(),
                settings: const RouteSettings(name: 'QuizPage'),
              ),
            )
            .ignore();
      });
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(
              flex: 75,
              child: OnboardingPageContent(item: item),
            ),
            Flexible(
              flex: 25,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      if (isDark) Colors.black else Colors.white,
                      (isDark ? Colors.black : Colors.white).withValues(
                        alpha: 0,
                      ),
                    ],
                    stops: const [0.6, 1.0],
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'No account needed',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: isDark ? Colors.grey[400] : Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      flex: 4,
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: startQuiz,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Find my match — 2 min',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Flexible(
                      child: InkWell(
                        onTap: () async {
                          sl<AnalyticsService>()
                              .logOnboardingSkipped(stepId: 'welcome')
                              .ignore();
                          onExploreBreeds();
                          await finishOnboarding(destination: 'explore');
                        },
                        child: Text(
                          'Explore breeds',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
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
