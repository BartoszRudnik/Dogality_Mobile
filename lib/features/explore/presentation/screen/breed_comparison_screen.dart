import 'package:dogality/features/explore/presentation/widgets/ai_report_section.dart';
import 'package:dogality/features/explore/presentation/widgets/breed_comparison_header.dart';
import 'package:dogality/features/explore/presentation/widgets/breed_comparison_row.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class BreedComparisonScreen extends StatelessWidget {
  const BreedComparisonScreen({
    required this.breedA,
    required this.breedB,
    super.key,
  });

  final Breed breedA;
  final Breed breedB;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Comparison',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: BreedComparisonHeader(
                    breed: breedA,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'VS',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.grey[700] : Colors.grey[300],
                      fontSize: 20,
                    ),
                  ),
                ),
                Expanded(
                  child: BreedComparisonHeader(
                    breed: breedB,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            AIReportSection(
              breedA: breedA,
              breedB: breedB,
            ),
            const SizedBox(height: 32),
            BreedComparisonRow(
              label: 'Energy Level',
              valA: breedA.specs.energyLevel,
              valB: breedB.specs.energyLevel,
              icon: Icons.flash_on,
            ),
            BreedComparisonRow(
              label: 'Size',
              valA: breedA.specs.size,
              valB: breedB.specs.size,
              icon: Icons.height,
            ),
            BreedComparisonRow(
              label: 'Trainability',
              valA: breedA.specs.trainability,
              valB: breedB.specs.trainability,
              icon: Icons.school,
            ),
            BreedComparisonRow(
              label: 'Good with Kids',
              valA: breedA.specs.kidsFriendly,
              valB: breedB.specs.kidsFriendly,
              icon: Icons.child_care,
            ),
            BreedComparisonRow(
              label: 'Barking',
              valA: breedA.specs.barkingLevel,
              valB: breedB.specs.barkingLevel,
              icon: Icons.volume_up,
            ),
            BreedComparisonRow(
              label: 'Grooming',
              valA: breedA.specs.groomingNeeds,
              valB: breedB.specs.groomingNeeds,
              icon: Icons.cut,
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.surfaceDark : AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    'Quick Summary',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${breedA.name} is generally ${_compareText(breedA, breedB)}. Choose ${breedB.name} if you prefer ${_preferenceText(breedB)}.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: isDark ? AppColors.textDarkSecondary : AppColors.textLightSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  String _compareText(Breed a, Breed b) {
    if (a.specs.energyLevel > b.specs.energyLevel) return 'more energetic';
    if (a.specs.size > b.specs.size) return 'larger';
    return 'different in style';
  }

  String _preferenceText(Breed b) {
    if (b.specs.energyLevel < 3) return 'a calmer companion';
    if (b.specs.groomingNeeds > 3) return 'grooming routines';
    return 'something specific';
  }
}
