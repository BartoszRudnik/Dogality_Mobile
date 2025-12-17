import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/core/services/share_service.dart';
import 'package:dogality/features/breed_report/presentation/cubit/breed_report_availability_cubit.dart';
import 'package:dogality/features/breed_report/presentation/page/report_page.dart';
import 'package:dogality/features/history/domain/entities/quiz_result.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SavedDogCard extends StatelessWidget {
  const SavedDogCard({
    required this.result,
    required this.onTap,
    required this.onDelete,
    this.heroTag,
    super.key,
  });

  final QuizResult result;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final breed = result.topMatchBreed;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final titleColor = isDark
        ? AppColors.textDarkPrimary
        : AppColors.secondary;
    final dateColor = isDark
        ? AppColors.textDarkSecondary
        : Colors.grey[500];

    final badgeBg = AppColors.primary.withValues(alpha: 0.15);
    final badgeText = isDark ? AppColors.primary : const Color(0xFF009E91);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            if (!isDark)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          children: [
            DogImage(
              heroTag: heroTag,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(16),
              ),
              imageUrl: breed.imageUrlEndpoint,
              width: 100,
              height: 100,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      breed.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Saved on ${_formatDate(result.date)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: dateColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (result.matchPercentage > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${result.matchPercentage}% Match',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: badgeText,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.share,
                    color: isDark ? Colors.grey[400] : Colors.grey[500],
                    size: 20,
                  ),
                  tooltip: 'Share Result',
                  onPressed: () async {
                    await sl<ShareService>().shareBreedResult(
                      context: context,
                      breed: result.topMatchBreed,
                      matchPercentage: result.matchPercentage,
                    );
                  },
                ),
                BlocProvider(
                  create: (_) =>
                      sl<BreedReportAvailabilityCubit>()
                        ..checkBreedReportAvailability(breed.id).ignore(),
                  child:
                      BlocBuilder<
                        BreedReportAvailabilityCubit,
                        BreedReportAvailabilityState
                      >(
                        builder: (context, state) {
                          if (state is BreedReportAvailable) {
                            return IconButton(
                              icon: const Icon(
                                Icons.description,
                                color: Colors.green,
                              ),
                              tooltip: 'View AI Report',
                              onPressed: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ReportPage(
                                      breed: breed,
                                      initialReport: state.report,
                                    ),
                                    settings: const RouteSettings(
                                      name: 'PremiumReportPage',
                                    ),
                                  ),
                                );
                              },
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
}
