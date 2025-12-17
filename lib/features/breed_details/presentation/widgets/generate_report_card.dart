import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/purchase_service.dart';
import 'package:dogality/features/breed_report/presentation/cubit/breed_report_availability_cubit.dart';
import 'package:dogality/features/breed_report/presentation/page/paywall_page.dart';
import 'package:dogality/features/breed_report/presentation/page/report_page.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GenerateReportCard extends StatelessWidget {
  const GenerateReportCard({
    required this.breed,
    super.key,
  });

  final Breed breed;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<BreedReportAvailabilityCubit>()
            ..checkBreedReportAvailability(breed.id).ignore(),
      child:
          BlocBuilder<
            BreedReportAvailabilityCubit,
            BreedReportAvailabilityState
          >(
            builder: (context, state) {
              final theme = Theme.of(context);
              final isDark = theme.brightness == Brightness.dark;

              var title = 'AI-Powered Report';
              var description =
                  'Generate a detailed AI report about this breed: training tips, health risks, monthly costs and more.';
              var buttonText = 'Generate Report';
              var buttonIcon = Icons.auto_awesome;
              var buttonColor = AppColors.primary;

              VoidCallback? onPressed;

              if (state is BreedReportAvailable) {
                title = 'Report Ready';
                description =
                    'Your AI report for ${breed.name} is ready. View training tips, health insights and costs.';
                buttonText = 'View Full Report';
                buttonIcon = Icons.description;
                buttonColor = Colors.green;

                onPressed = () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => ReportPage(
                        breed: breed,
                        initialReport: state.report,
                      ),
                      settings: const RouteSettings(
                        name: 'PremiumReportPage',
                      ),
                    ),
                  );
                };
              } else {
                onPressed = () async {
                  sl<AnalyticsService>()
                      .logClickGenerateReport(
                        breedId: breed.id,
                      )
                      .ignore();

                  final isPremium = await sl<PurchaseService>().isPremium;

                  if (!isPremium && context.mounted) {
                    final navigator = Navigator.of(context);

                    await HapticFeedback.mediumImpact();

                    final success = await navigator.push<bool>(
                      MaterialPageRoute(
                        builder: (_) => const PaywallPage(),
                        fullscreenDialog: true,
                        settings: const RouteSettings(name: 'PaywallPage'),
                      ),
                    );

                    if (success != true) return;
                  }

                  if (context.mounted) {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ReportPage(breed: breed),
                        settings: const RouteSettings(
                          name: 'PremiumReportPage',
                        ),
                      ),
                    );

                    if (context.mounted) {
                      context
                          .read<BreedReportAvailabilityCubit>()
                          .checkBreedReportAvailability(
                            breed.id,
                          )
                          .ignore();
                    }
                  }
                };
              }

              final isLoading = state is BreedReportAvailabilityLoading;

              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: state is BreedReportAvailable
                        ? Colors.green
                        : AppColors.primary.withValues(alpha: 0.3),
                    width: 2,
                  ),
                  boxShadow: isDark
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                (state is BreedReportAvailable
                                        ? Colors.green
                                        : AppColors.primary)
                                    .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            buttonIcon,
                            color: state is BreedReportAvailable
                                ? Colors.green
                                : AppColors.primary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: isDark
                                          ? AppColors.textDarkPrimary
                                          : AppColors.secondary,
                                    ),
                              ),
                              if (state is BreedReportAvailable)
                                Text(
                                  'UNLOCKED',
                                  style: theme.textTheme.labelSmall
                                      ?.copyWith(
                                        color: Colors.green,
                                        fontWeight: FontWeight.w600,
                                        letterSpacing: 1,
                                      ),
                                )
                              else
                                Text(
                                  'Premium Feature',
                                  style: theme.textTheme.labelSmall
                                      ?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark
                            ? AppColors.textDarkSecondary
                            : AppColors.textLightSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isLoading ? null : onPressed,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: buttonColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: isLoading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Icon(buttonIcon, size: 20),
                        label: Text(
                          isLoading ? 'Checking...' : buttonText,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }
}
