import 'package:dogality/features/history/presentation/cubit/reports_history_cubit.dart';
import 'package:dogality/features/history/presentation/widgets/comparison_card.dart';
import 'package:dogality/features/history/presentation/widgets/single_report_card.dart';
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
            return _buildEmptyState(context);
          }

          return RefreshIndicator(
            onRefresh: () =>
                context.read<ReportsHistoryCubit>().loadReports(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (state.singleReports.isNotEmpty) ...[
                  _buildSectionHeader(context, 'Breed Reports'),
                  ...state.singleReports.map(
                    (item) => SingleReportCard(item: item),
                  ),
                  const SizedBox(height: 24),
                ],

                if (state.comparisons.isNotEmpty) ...[
                  _buildSectionHeader(context, 'Comparisons'),
                  ...state.comparisons.map(
                    (item) => ComparisonCard(item: item),
                  ),
                ],
              ],
            ),
          );
        }

        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Failed to load reports'),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () =>
                    context.read<ReportsHistoryCubit>().loadReports(),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.grey[600],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No reports unlocked yet',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }
}
