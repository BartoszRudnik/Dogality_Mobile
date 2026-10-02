import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/utils/localized_error_message.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/auth/presentation/pages/login_page.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:dogality/features/breed_report/presentation/cubit/breed_report_cubit.dart';
import 'package:dogality/features/breed_report/presentation/page/breed_report_page.dart';
import 'package:dogality/features/breed_report/presentation/page/paywall_page.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GenerateReportCard extends StatelessWidget {
  const GenerateReportCard({
    required this.breed,
    this.paywallSource = 'breed_details',
    this.personalization,
    this.reportTitle,
    this.reportDescription,
    this.ctaLabel,
    super.key,
  });

  final Breed breed;
  final String paywallSource;
  final BreedReportPersonalization? personalization;
  final String? reportTitle;
  final String? reportDescription;
  final String? ctaLabel;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<BreedReportCubit>()
        ..checkBreedReportAvailability(
          breed.id,
          personalization,
        ).ignore(),
      child: BlocConsumer<BreedReportCubit, BreedReportState>(
        listener: (context, state) async {
          if (state is BreedReportLoaded) {
            final breedReportCubit = context.read<BreedReportCubit>();

            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BreedReportPage(
                  breed: breed,
                  initialReport: state.report,
                  initialReportSource: state.source,
                  personalization: personalization,
                ),
                settings: const RouteSettings(name: 'PremiumReportPage'),
              ),
            );

            await breedReportCubit.checkBreedReportAvailability(
              breed.id,
              personalization,
            );
          } else if (state is BreedReportPremiumRequired) {
            final breedReportCubit = context.read<BreedReportCubit>();

            await HapticFeedback.mediumImpact();

            if (!context.mounted) return;

            final success = await Navigator.of(context).push<bool>(
              MaterialPageRoute(
                builder: (_) => PaywallPage(
                  analyticsSource: paywallSource,
                  reportPreview: ReportPaywallPreview(
                    breedName: breed.name,
                    matchPercentage: personalization?.matchPercentage,
                    matchReasons: personalization?.matchReasons ?? const [],
                    warnings: personalization?.warnings ?? const [],
                  ),
                ),
                fullscreenDialog: true,
                settings: const RouteSettings(name: 'PaywallPage'),
              ),
            );

            if (success ?? false) {
              await breedReportCubit.generateBreedReportWithRetry(
                breedId: breed.id,
                breedName: breed.name,
                personalization: personalization,
              );
            }
          } else if (state is BreedReportAccountRequired) {
            final breedReportCubit = context.read<BreedReportCubit>();
            final authCubit = context.read<AuthCubit>();

            sl<AnalyticsService>()
                .logAccountRequiredShown(source: paywallSource)
                .ignore();

            await Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (context) => LoginPage(analyticsSource: paywallSource),
                settings: const RouteSettings(name: 'LoginPage'),
              ),
            );

            final authState = authCubit.state;

            if (authState.status == AuthStatus.authenticated) {
              await breedReportCubit.generateBreedReport(
                breedId: breed.id,
                breedName: breed.name,
                personalization: personalization,
              );
            }
          }
        },
        builder: (context, state) {
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;

          if (state is BreedReportError) {
            return Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.red.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: Colors.red,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.l10n.breedReportFailed,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.red[800],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    localizedErrorMessage(context, state.message),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red[600]),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await context
                            .read<BreedReportCubit>()
                            .generateBreedReport(
                              breedId: breed.id,
                              breedName: breed.name,
                              personalization: personalization,
                            );
                      },
                      icon: const Icon(Icons.refresh, size: 20),
                      label: Text(context.l10n.tryAgain),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          var title = reportTitle ?? context.l10n.breedReportAiTitle;
          var description =
              reportDescription ?? context.l10n.breedReportAiDescription;
          var buttonText = ctaLabel ?? context.l10n.breedReportGenerate;
          var buttonIcon = Icons.auto_awesome;
          var buttonColor = AppColors.primary;
          var premiumLabelText = context.l10n.breedReportPremiumFeature;
          var premiumLabelColor = AppColors.primary;

          if (state is BreedReportAvailable) {
            title = context.l10n.breedReportReady;
            description = context.l10n.breedReportReadyDescription(breed.name);
            buttonText = context.l10n.breedReportViewFull;
            buttonIcon = Icons.description;
            buttonColor = Colors.green;
            premiumLabelText = context.l10n.breedReportUnlocked;
            premiumLabelColor = Colors.green;
          }

          final isLoading = state is BreedReportLoading;

          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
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
                                .withValues(
                                  alpha: 0.1,
                                ),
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
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? AppColors.textDarkPrimary
                                  : AppColors.secondary,
                            ),
                          ),
                          Text(
                            premiumLabelText,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: premiumLabelColor,
                              fontWeight: FontWeight.w600,
                              letterSpacing: state is BreedReportAvailable
                                  ? 1
                                  : 0,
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
                    onPressed: isLoading
                        ? null
                        : () async {
                            sl<AnalyticsService>()
                                .logReportCtaTapped(
                                  breedId: breed.id,
                                  source: paywallSource,
                                )
                                .ignore();
                            if (paywallSource == 'quiz_results_preview') {
                              sl<AnalyticsService>()
                                  .logReportSampleCtaTapped(breedId: breed.id)
                                  .ignore();
                            }
                            if (state is! BreedReportAvailable) {
                              sl<AnalyticsService>()
                                  .logPersonalizeReportTapped(
                                    breedId: breed.id,
                                    source: paywallSource,
                                  )
                                  .ignore();
                            }

                            if (state is BreedReportAvailable) {
                              context
                                  .read<BreedReportCubit>()
                                  .setLoadedBreedReport(state.report);
                            } else {
                              await context
                                  .read<BreedReportCubit>()
                                  .generateBreedReport(
                                    breedId: breed.id,
                                    breedName: breed.name,
                                    personalization: personalization,
                                  );
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: buttonColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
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
                      isLoading ? context.l10n.breedReportChecking : buttonText,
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
