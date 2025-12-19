import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/dogality_markdown_viewer.dart';
import 'package:dogality/features/breed_report/presentation/cubit/breed_report_cubit.dart';
import 'package:dogality/features/breed_report/presentation/widget/pdf_export_button.dart';
import 'package:dogality/features/history/domain/entities/unlocked_report_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SingleReportCard extends StatelessWidget {
  const SingleReportCard({
    required this.item,
    super.key,
  });

  final UnlockedReportItem item;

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
          floatingActionButton:
              BlocBuilder<BreedReportCubit, BreedReportState>(
                builder: (context, state) {
                  if (state is BreedReportLoaded) {
                    return PDFExportButton(
                      markdownContent: state.report.markdownContent,
                      title: name,
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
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
}
