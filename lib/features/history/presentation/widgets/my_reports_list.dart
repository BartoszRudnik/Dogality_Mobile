import 'package:dogality/features/history/presentation/cubit/reports_history_cubit.dart';
import 'package:dogality/features/history/presentation/widgets/comparison_card.dart';
import 'package:dogality/features/history/presentation/widgets/my_reports_empty_state.dart';
import 'package:dogality/features/history/presentation/widgets/my_reports_list_section_header.dart';
import 'package:dogality/features/history/presentation/widgets/single_report_card.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyReportsList extends StatelessWidget {
  const MyReportsList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReportsHistoryCubit, ReportsHistoryState>(
      builder: (context, state) {
        if (state is ReportsHistoryLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is ReportsHistoryLoaded) {
          if (state.isEmpty) {
            return const MyReportsEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () => context.read<ReportsHistoryCubit>().loadReports(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (state.singleReports.isNotEmpty) ...[
                  MyReportsListSectionHeader(
                    title: context.l10n.historyBreedReports,
                  ),
                  ...state.singleReports.map(
                    (item) => SingleReportCard(item: item),
                  ),
                  const SizedBox(height: 24),
                ],

                if (state.comparisons.isNotEmpty) ...[
                  MyReportsListSectionHeader(
                    title: context.l10n.historyComparisonReports,
                  ),
                  ...state.comparisons.map(
                    (item) => ComparisonCard(item: item),
                  ),
                  const SizedBox(height: 24),
                ],
              ],
            ),
          );
        }

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(context.l10n.historyReportsLoadFailed),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () =>
                    context.read<ReportsHistoryCubit>().loadReports(),
                child: Text(context.l10n.tryAgain),
              ),
            ],
          ),
        );
      },
    );
  }
}
