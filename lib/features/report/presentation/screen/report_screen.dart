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

class PremiumReportGridStats extends StatelessWidget {
  const PremiumReportGridStats({
    required this.report,
    required this.goldColor,
    super.key,
  });

  final BreedReport report;
  final Color goldColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: PremiumReportStatTile(
            label: 'Monthly Cost',
            value: '\$${report.monthlyCostUsd}',
            icon: Icons.attach_money,
            color: Colors.green,
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: PremiumReportStatTile(
            label: 'Best For',
            value: report.bestFor,
            icon: Icons.home,
            color: goldColor,
            isDark: isDark,
          ),
        ),
      ],
    );
  }
}

class PremiumReportStatTile extends StatelessWidget {
  const PremiumReportStatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isDark,
    super.key,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      height: 110,
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const Spacer(),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

class PremiumReportSectionTitle extends StatelessWidget {
  const PremiumReportSectionTitle({
    required this.title,
    required this.icon,
    super.key,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.secondary),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class PremiumReportListItem extends StatelessWidget {
  const PremiumReportListItem({
    required this.text,
    required this.bulletColor,
    super.key,
  });

  final String text;
  final Color bulletColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Icon(
              Icons.check_circle,
              color: bulletColor,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class PremiumReportFunFactCard extends StatelessWidget {
  const PremiumReportFunFactCard({
    required this.funFact,
    required this.goldColor,
    super.key,
  });

  final String funFact;
  final Color goldColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: goldColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: goldColor.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.lightbulb, color: goldColor, size: 32),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Did You Know?',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.orange[800],
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  funFact,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.orange[900],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
