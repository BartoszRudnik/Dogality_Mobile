import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/dogality_markdown_viewer.dart';
import 'package:dogality/features/breed_report/presentation/cubit/breed_report_cubit.dart';
import 'package:dogality/features/explore/presentation/cubit/comparison_cubit.dart';
import 'package:dogality/features/history/domain/entities/unlocked_comparison_item.dart';
import 'package:dogality/features/history/domain/entities/unlocked_report_item.dart';
import 'package:dogality/features/history/presentation/cubit/reports_history_cubit.dart';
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
                    (item) => _buildSingleReportCard(context, item),
                  ),
                  const SizedBox(height: 24),
                ],

                if (state.comparisons.isNotEmpty) ...[
                  _buildSectionHeader(context, 'Comparisons'),
                  ...state.comparisons.map(
                    (item) => _buildComparisonCard(context, item),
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

  Widget _buildSingleReportCard(
    BuildContext context,
    UnlockedReportItem item,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.pets, color: Colors.blue),
        ),
        title: Text(
          item.breedName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('Unlocked: ${_formatDate(item.unlockedAt)}'),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey,
        ),
        onTap: () => _openReportViewer(context, item.id, item.breedName),
      ),
    );
  }

  Widget _buildComparisonCard(
    BuildContext context,
    UnlockedComparisonItem item,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.purple.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.compare_arrows, color: Colors.purple),
        ),
        title: Text(
          '${item.breed1} vs ${item.breed2}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text('Unlocked: ${_formatDate(item.unlockedAt)}'),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey,
        ),
        onTap: () =>
            _openComparisonViewer(context, item.breed1, item.breed2),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _openReportViewer(
    BuildContext context,
    String id,
    String name,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(name)),
          body: BlocProvider(
            create: (_) => sl<BreedReportCubit>()
              ..generateBreedReport(breedName: name, breedId: id).ignore(),
            child: BlocBuilder<BreedReportCubit, BreedReportState>(
              builder: (context, state) {
                if (state is BreedReportLoaded) {
                  return SingleChildScrollView(
                    child: DogalityMarkdownViewer(
                      content: state.report.markdownContent,
                      padding: const EdgeInsets.all(16),
                    ),
                  );
                }
                if (state is BreedReportError) {
                  return Center(child: Text(state.message));
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openComparisonViewer(
    BuildContext context,
    String breed1,
    String breed2,
  ) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text('$breed1 vs $breed2')),
          body: BlocProvider(
            create: (_) =>
                sl<ComparisonCubit>()
                  ..generateComparison(breed1, breed2).ignore(),
            child: BlocBuilder<ComparisonCubit, ComparisonState>(
              builder: (context, state) {
                if (state is ComparisonSuccess) {
                  return SingleChildScrollView(
                    child: DogalityMarkdownViewer(
                      content: state.report.markdownContent,
                      padding: const EdgeInsets.all(16),
                    ),
                  );
                }
                if (state is ComparisonFailure) {
                  return Center(child: Text(state.message));
                }
                return const Center(child: CircularProgressIndicator());
              },
            ),
          ),
        ),
      ),
    );
  }
}
