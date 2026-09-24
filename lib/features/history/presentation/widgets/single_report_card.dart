import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/presentation/widgets/dog_image.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/presentation/page/breed_report_page.dart';
import 'package:dogality/features/history/domain/entities/unlocked_report_item.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';

class SingleReportCard extends HookWidget {
  const SingleReportCard({
    required this.item,
    super.key,
  });

  final UnlockedReportItem item;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final breedSnapshot = useFuture(
      useMemoized(
        () => sl<BreedsRepository>().getBreedById(item.breedId),
        [item.breedId, languageCode],
      ),
    );
    final breed = breedSnapshot.data;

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
        leading: breed == null
            ? Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.pets, color: Colors.blue),
              )
            : DogImage(
                borderRadius: BorderRadius.circular(8),
                imageUrl: breed.imageUrlEndpoint,
                width: 70,
                height: 70,
                heroTag: 'myDogalityReports${breed.imageUrlEndpoint}',
              ),
        title: Text(
          breed?.name ?? item.breedName,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          context.l10n.historyUnlocked(
            _formatDate(context, item.unlockedAt),
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Colors.grey,
        ),
        onTap: () => _openReportViewer(context, item),
      ),
    );
  }

  String _formatDate(BuildContext context, DateTime date) {
    return DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date);
  }

  Future<void> _openReportViewer(
    BuildContext context,
    UnlockedReportItem item,
  ) async {
    final navigator = Navigator.of(context);
    final breed = await sl<BreedsRepository>().getBreedById(item.breedId);

    if (breed != null) {
      await navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => BreedReportPage(
            breed: breed,
            initialReport: item.markdownContent == null
                ? null
                : BreedReport(markdownContent: item.markdownContent!),
          ),
          settings: const RouteSettings(name: 'BreedReportPage'),
        ),
      );
    }
  }
}
