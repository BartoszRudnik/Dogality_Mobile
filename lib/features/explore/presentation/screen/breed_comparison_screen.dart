import 'package:dogality/core/presentation/widgets/adaptive_layout.dart';
import 'package:dogality/features/explore/presentation/widgets/ai_report_section.dart';
import 'package:dogality/features/explore/presentation/widgets/breed_comparison_header.dart';
import 'package:dogality/features/explore/presentation/widgets/breed_comparison_row.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class BreedComparisonScreen extends StatelessWidget {
  const BreedComparisonScreen({
    required this.breedA,
    required this.breedB,
    required this.analyticsSource,
    super.key,
  });

  final Breed breedA;
  final Breed breedB;
  final String analyticsSource;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final biggestDifferences = _biggestDifferences(context, breedA, breedB);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.comparisonTitle,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: context.l10n.comparisonChangeBreeds,
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
        ],
      ),
      body: DogalityContent(
        child: SingleChildScrollView(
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
                analyticsSource: analyticsSource,
              ),
              const SizedBox(height: 32),
              BreedComparisonRow(
                label: context.l10n.comparisonEnergy,
                valA: breedA.specs.energyLevel,
                valB: breedB.specs.energyLevel,
                icon: Icons.flash_on,
                descriptorA: _descriptor(
                  context,
                  _ComparisonMetric.energy,
                  breedA.specs.energyLevel,
                  breedB.specs.energyLevel,
                ),
                descriptorB: _descriptor(
                  context,
                  _ComparisonMetric.energy,
                  breedB.specs.energyLevel,
                  breedA.specs.energyLevel,
                ),
              ),
              BreedComparisonRow(
                label: context.l10n.comparisonSize,
                valA: breedA.specs.size,
                valB: breedB.specs.size,
                icon: Icons.height,
                descriptorA: _descriptor(
                  context,
                  _ComparisonMetric.size,
                  breedA.specs.size,
                  breedB.specs.size,
                ),
                descriptorB: _descriptor(
                  context,
                  _ComparisonMetric.size,
                  breedB.specs.size,
                  breedA.specs.size,
                ),
              ),
              BreedComparisonRow(
                label: context.l10n.comparisonTrainability,
                valA: breedA.specs.trainability,
                valB: breedB.specs.trainability,
                icon: Icons.school,
                descriptorA: _descriptor(
                  context,
                  _ComparisonMetric.trainability,
                  breedA.specs.trainability,
                  breedB.specs.trainability,
                ),
                descriptorB: _descriptor(
                  context,
                  _ComparisonMetric.trainability,
                  breedB.specs.trainability,
                  breedA.specs.trainability,
                ),
              ),
              BreedComparisonRow(
                label: context.l10n.comparisonKids,
                valA: breedA.specs.kidsFriendly,
                valB: breedB.specs.kidsFriendly,
                icon: Icons.child_care,
                descriptorA: _descriptor(
                  context,
                  _ComparisonMetric.kids,
                  breedA.specs.kidsFriendly,
                  breedB.specs.kidsFriendly,
                ),
                descriptorB: _descriptor(
                  context,
                  _ComparisonMetric.kids,
                  breedB.specs.kidsFriendly,
                  breedA.specs.kidsFriendly,
                ),
              ),
              BreedComparisonRow(
                label: context.l10n.comparisonBarking,
                valA: breedA.specs.barkingLevel,
                valB: breedB.specs.barkingLevel,
                icon: Icons.volume_up,
                descriptorA: _descriptor(
                  context,
                  _ComparisonMetric.barking,
                  breedA.specs.barkingLevel,
                  breedB.specs.barkingLevel,
                ),
                descriptorB: _descriptor(
                  context,
                  _ComparisonMetric.barking,
                  breedB.specs.barkingLevel,
                  breedA.specs.barkingLevel,
                ),
              ),
              BreedComparisonRow(
                label: context.l10n.comparisonGrooming,
                valA: breedA.specs.groomingNeeds,
                valB: breedB.specs.groomingNeeds,
                icon: Icons.cut,
                descriptorA: _descriptor(
                  context,
                  _ComparisonMetric.grooming,
                  breedA.specs.groomingNeeds,
                  breedB.specs.groomingNeeds,
                ),
                descriptorB: _descriptor(
                  context,
                  _ComparisonMetric.grooming,
                  breedB.specs.groomingNeeds,
                  breedA.specs.groomingNeeds,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.surfaceDark
                      : AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      context.l10n.comparisonWhatDiffersMost,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (biggestDifferences.isEmpty)
                      Text(
                        context.l10n.comparisonAlignedDescription,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: isDark
                              ? AppColors.textDarkSecondary
                              : AppColors.textLightSecondary,
                          height: 1.35,
                        ),
                      )
                    else
                      ...biggestDifferences.map(
                        (difference) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.compare_arrows_rounded,
                                color: AppColors.primary,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${difference.label}: ',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      TextSpan(
                                        text:
                                            '${breedA.name}: ${difference.breedADescription} (${difference.breedAValue}/5) · ${breedB.name}: ${difference.breedBDescription} (${difference.breedBValue}/5)',
                                      ),
                                    ],
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: isDark
                                        ? AppColors.textDarkSecondary
                                        : AppColors.textLightSecondary,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  List<_ComparisonDifference> _biggestDifferences(
    BuildContext context,
    Breed a,
    Breed b,
  ) {
    final differences =
        <_ComparisonDifference>[
            _ComparisonDifference(
              label: context.l10n.comparisonEnergy,
              breedAValue: a.specs.energyLevel,
              breedBValue: b.specs.energyLevel,
              breedADescription: _descriptor(
                context,
                _ComparisonMetric.energy,
                a.specs.energyLevel,
                b.specs.energyLevel,
              ),
              breedBDescription: _descriptor(
                context,
                _ComparisonMetric.energy,
                b.specs.energyLevel,
                a.specs.energyLevel,
              ),
            ),
            _ComparisonDifference(
              label: context.l10n.comparisonSize,
              breedAValue: a.specs.size,
              breedBValue: b.specs.size,
              breedADescription: _descriptor(
                context,
                _ComparisonMetric.size,
                a.specs.size,
                b.specs.size,
              ),
              breedBDescription: _descriptor(
                context,
                _ComparisonMetric.size,
                b.specs.size,
                a.specs.size,
              ),
            ),
            _ComparisonDifference(
              label: context.l10n.comparisonTrainability,
              breedAValue: a.specs.trainability,
              breedBValue: b.specs.trainability,
              breedADescription: _descriptor(
                context,
                _ComparisonMetric.trainability,
                a.specs.trainability,
                b.specs.trainability,
              ),
              breedBDescription: _descriptor(
                context,
                _ComparisonMetric.trainability,
                b.specs.trainability,
                a.specs.trainability,
              ),
            ),
            _ComparisonDifference(
              label: context.l10n.comparisonKids,
              breedAValue: a.specs.kidsFriendly,
              breedBValue: b.specs.kidsFriendly,
              breedADescription: _descriptor(
                context,
                _ComparisonMetric.kids,
                a.specs.kidsFriendly,
                b.specs.kidsFriendly,
              ),
              breedBDescription: _descriptor(
                context,
                _ComparisonMetric.kids,
                b.specs.kidsFriendly,
                a.specs.kidsFriendly,
              ),
            ),
            _ComparisonDifference(
              label: context.l10n.comparisonBarking,
              breedAValue: a.specs.barkingLevel,
              breedBValue: b.specs.barkingLevel,
              breedADescription: _descriptor(
                context,
                _ComparisonMetric.barking,
                a.specs.barkingLevel,
                b.specs.barkingLevel,
              ),
              breedBDescription: _descriptor(
                context,
                _ComparisonMetric.barking,
                b.specs.barkingLevel,
                a.specs.barkingLevel,
              ),
            ),
            _ComparisonDifference(
              label: context.l10n.comparisonGrooming,
              breedAValue: a.specs.groomingNeeds,
              breedBValue: b.specs.groomingNeeds,
              breedADescription: _descriptor(
                context,
                _ComparisonMetric.grooming,
                a.specs.groomingNeeds,
                b.specs.groomingNeeds,
              ),
              breedBDescription: _descriptor(
                context,
                _ComparisonMetric.grooming,
                b.specs.groomingNeeds,
                a.specs.groomingNeeds,
              ),
            ),
          ]
          ..removeWhere((difference) => difference.delta == 0)
          ..sort((left, right) => right.delta.compareTo(left.delta));
    return differences.take(3).toList();
  }

  String _descriptor(
    BuildContext context,
    _ComparisonMetric metric,
    int value,
    int otherValue,
  ) {
    if (value == otherValue) return context.l10n.comparisonSimilar;

    final isHigher = value > otherValue;
    return switch (metric) {
      _ComparisonMetric.energy =>
        isHigher
            ? context.l10n.comparisonMoreEnergetic
            : context.l10n.comparisonCalmer,
      _ComparisonMetric.size =>
        isHigher
            ? context.l10n.comparisonLarger
            : context.l10n.comparisonMoreCompact,
      _ComparisonMetric.trainability =>
        isHigher
            ? context.l10n.comparisonEasierToTrain
            : context.l10n.comparisonMoreIndependent,
      _ComparisonMetric.kids =>
        isHigher
            ? context.l10n.comparisonMoreChildFriendly
            : context.l10n.comparisonLessChildFocused,
      _ComparisonMetric.barking =>
        isHigher
            ? context.l10n.comparisonMoreVocal
            : context.l10n.comparisonQuieter,
      _ComparisonMetric.grooming =>
        isHigher
            ? context.l10n.comparisonMoreGrooming
            : context.l10n.comparisonLowerMaintenance,
    };
  }
}

enum _ComparisonMetric { energy, size, trainability, kids, barking, grooming }

class _ComparisonDifference {
  const _ComparisonDifference({
    required this.label,
    required this.breedAValue,
    required this.breedBValue,
    required this.breedADescription,
    required this.breedBDescription,
  });

  final String label;
  final int breedAValue;
  final int breedBValue;
  final String breedADescription;
  final String breedBDescription;

  int get delta => (breedAValue - breedBValue).abs();
}
