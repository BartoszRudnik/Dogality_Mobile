import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:dogality/features/onboarding/presentation/helpers/onboarding_item.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class OnboardingPageContent extends StatelessWidget {
  const OnboardingPageContent({required this.item, super.key});

  final OnboardingItem item;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Dogality',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              const Dogi(
                mood: DogiMood.idle,
                screen: 'onboarding',
                contextName: 'welcome',
                size: 180,
              ),
              const SizedBox(height: 20),
              Text(
                context.l10n.dogiHello,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.dogiWelcome,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              Text(
                item.title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
