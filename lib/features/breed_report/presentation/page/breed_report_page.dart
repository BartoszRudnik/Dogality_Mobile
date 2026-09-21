import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/utils/localized_error_message.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:dogality/features/breed_report/presentation/cubit/breed_report_cubit.dart';
import 'package:dogality/features/breed_report/presentation/screen/breed_report_screen.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/presentation/page/scanning_rade_page.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class BreedReportPage extends HookWidget {
  const BreedReportPage({
    required this.breed,
    this.initialReport,
    this.initialReportSource,
    this.personalization,
    super.key,
  });

  final Breed breed;
  final BreedReport? initialReport;
  final BreedReportSource? initialReportSource;
  final BreedReportPersonalization? personalization;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BreedReportCubit>(
      create: (context) => sl<BreedReportCubit>(),
      child: HookBuilder(
        builder: (context) {
          useEffect(
            () {
              final cubit = context.read<BreedReportCubit>();

              if (initialReport != null) {
                cubit.setLoadedBreedReport(
                  initialReport!,
                  source: initialReportSource ?? BreedReportSource.cache,
                );
              } else {
                cubit
                    .generateBreedReport(
                      breedName: breed.name,
                      breedId: breed.id,
                      personalization: personalization,
                    )
                    .ignore();
              }

              return null;
            },
            [],
          );

          return Scaffold(
            body: BlocConsumer<BreedReportCubit, BreedReportState>(
              listenWhen: (previous, current) =>
                  previous is! BreedReportLoaded &&
                  current is BreedReportLoaded,
              listener: (context, state) {
                if (state is BreedReportLoaded) {
                  sl<AnalyticsService>()
                      .logReportViewed(
                        breedId: breed.id,
                        source: state.source.analyticsValue,
                      )
                      .ignore();
                }
              },
              builder: (context, state) {
                if (state is BreedReportLoading) {
                  return ScanningRadarPage(
                    messages: [
                      context.l10n.reportLoadingConnecting,
                      context.l10n.reportLoadingHealth,
                      context.l10n.reportLoadingTraining,
                      context.l10n.reportLoadingCosts,
                      context.l10n.reportLoadingInsights,
                      context.l10n.reportLoadingFinalizing,
                    ],
                  );
                } else if (state is BreedReportError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 48,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          localizedErrorMessage(context, state.message),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () => context
                              .read<BreedReportCubit>()
                              .generateBreedReport(
                                breedName: breed.name,
                                breedId: breed.id,
                                personalization: personalization,
                              ),
                          child: Text(context.l10n.tryAgain),
                        ),
                      ],
                    ),
                  );
                } else if (state is BreedReportLoaded) {
                  return BreedReportScreen(
                    breed: breed,
                    report: state.report,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          );
        },
      ),
    );
  }
}
