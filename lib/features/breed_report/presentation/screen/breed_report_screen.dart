import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/core/presentation/widgets/dogality_markdown_viewer.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/presentation/widget/pdf_export_button.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class BreedReportScreen extends StatefulWidget {
  const BreedReportScreen({
    required this.breed,
    required this.report,
    super.key,
  });

  final Breed breed;
  final BreedReport report;

  @override
  State<BreedReportScreen> createState() => _BreedReportScreenState();
}

class _BreedReportScreenState extends State<BreedReportScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      sl<ReviewService>()
          .requestReviewIfEligible(ReviewTrigger.reportViewed)
          .ignore();
    });
  }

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
                title: Text(
                  widget.breed.name,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      const Shadow(color: Colors.black54, blurRadius: 8),
                    ],
                  ),
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    DogImage(imageUrl: widget.breed.imageUrlEndpoint),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black87],
                          stops: [0.6, 1.0],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate(
                  [
                    DogalityMarkdownViewer(
                      content: widget.report.markdownContent,
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: PDFExportButton(
        markdownContent: widget.report.markdownContent,
        title: widget.breed.name,
      ),
    );
  }
}
