import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/dogality_markdown_viewer.dart';
import 'package:dogality/features/breed_report/presentation/widget/pdf_export_button.dart';
import 'package:dogality/features/explore/presentation/cubit/comparison_cubit.dart';
import 'package:dogality/features/history/domain/entities/unlocked_comparison_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ComparisonCard extends StatelessWidget {
  const ComparisonCard({
    required this.item,
    super.key,
  });

  final UnlockedComparisonItem item;

  @override
  Widget build(BuildContext context) {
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
          floatingActionButton:
              BlocBuilder<ComparisonCubit, ComparisonState>(
                builder: (context, state) {
                  if (state is ComparisonSuccess) {
                    return PDFExportButton(
                      markdownContent: state.report.markdownContent,
                      title: '$breed1 vs $breed2',
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
