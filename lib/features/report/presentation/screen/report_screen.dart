import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/report/domain/entities/breed_report.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class PremiumReportPage extends StatelessWidget {
  const PremiumReportPage({
    required this.breed,
    required this.report,
    super.key,
  });

  final Breed breed;
  final BreedReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const goldColor = Color(0xFFFFD700);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: AppColors.secondary,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                breed.name,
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
                  DogImage(imageUrl: breed.imageUrlEndpoint),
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
            actions: [
              IconButton(
                icon: const Icon(Icons.share, color: Colors.white),
                onPressed: () {},
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate(
                [
                  PremiumReportSummaryCard(
                    report: report,
                  ),
                  const SizedBox(height: 16),
                  PremiumReportGridStats(
                    report: report,
                    goldColor: goldColor,
                  ),
                  const SizedBox(height: 24),
                  const PremiumReportSectionTitle(
                    title: 'Training Tips',
                    icon: Icons.school,
                  ),
                  ...report.trainingTips.map(
                    (tip) => PremiumReportListItem(
                      text: tip,
                      bulletColor: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const PremiumReportSectionTitle(
                    title: 'Health Risks',
                    icon: Icons.medical_services,
                  ),
                  ...report.healthRisks.map(
                    (risk) => PremiumReportListItem(
                      text: risk,
                      bulletColor: Colors.orangeAccent,
                    ),
                  ),
                  const SizedBox(height: 24),
                  PremiumReportFunFactCard(
                    funFact: report.funFact,
                    goldColor: goldColor,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
