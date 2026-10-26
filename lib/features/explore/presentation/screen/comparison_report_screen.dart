import 'package:auto_size_text/auto_size_text.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/presentation/widgets/dogality_markdown_viewer.dart';
import 'package:dogality/features/breed_report/presentation/widget/pdf_export_button.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class ComparisonReportScreen extends StatelessWidget {
  const ComparisonReportScreen({
    required this.title,
    required this.markdownContent,
    super.key,
  });

  final String title;
  final String markdownContent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: DogalityContent(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 250,
              pinned: true,
              iconTheme: const IconThemeData(color: Colors.white),
              backgroundColor: AppColors.secondary,
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 32,
                ),
                centerTitle: true,
                title: AutoSizeText(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      const Shadow(color: Colors.black54, blurRadius: 8),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    DogalityMarkdownViewer(content: markdownContent),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: PDFExportButton(
        markdownContent: markdownContent,
        title: title,
      ),
    );
  }
}
