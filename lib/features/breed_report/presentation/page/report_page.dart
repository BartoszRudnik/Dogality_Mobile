import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/presentation/cubit/report_cubit.dart';
import 'package:dogality/features/breed_report/presentation/screen/report_screen.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/presentation/page/scanning_rade_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({
    required this.breed,
    this.initialReport,
    super.key,
  });

  final Breed breed;
  final BreedReport? initialReport;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = sl<ReportCubit>();

        if (initialReport != null) {
          cubit.setLoadedReport(initialReport!);
        } else {
          cubit
              .generateReport(
                breedName: breed.name,
                breedId: breed.id,
              )
              .ignore();
        }
        return cubit;
      },
      child: Scaffold(
        body: BlocBuilder<ReportCubit, ReportState>(
          builder: (context, state) {
            if (state is ReportLoading) {
              return const ScanningRadarPage(
                messages: [
                  'Connecting to AI Intelligence...',
                  'Analyzing breed health databases...',
                  'Compiling training strategies...',
                  'Estimating monthly costs...',
                  'Generating personalized insights...',
                  'Finalizing your Premium Report...',
                ],
              );
            } else if (state is ReportError) {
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
                      state.message,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () =>
                          context.read<ReportCubit>().generateReport(
                            breedName: breed.name,
                            breedId: breed.id,
                          ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            } else if (state is ReportLoaded) {
              return ReportScreen(breed: breed, report: state.report);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
