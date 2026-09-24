import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/explore/domain/repositories/comparison_repository.dart';
import 'package:dogality/features/explore/presentation/screen/comparison_report_screen.dart';
import 'package:dogality/features/history/domain/entities/unlocked_comparison_item.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:intl/intl.dart';

class ComparisonCard extends HookWidget {
  const ComparisonCard({
    required this.item,
    super.key,
  });

  final UnlockedComparisonItem item;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    final breeds = useFuture(
      useMemoized(
        () => sl<BreedsRepository>().getBreeds(),
        [languageCode],
      ),
    );
    final firstBreed = _findBreed(breeds.data, item.breed1Id, item.breed1);
    final secondBreed = _findBreed(breeds.data, item.breed2Id, item.breed2);
    final firstName = firstBreed?.name ?? item.breed1;
    final secondName = secondBreed?.name ?? item.breed2;
    final title = '$firstName vs $secondName';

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
          title,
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
        onTap: () => _openComparisonViewer(
          context,
          title,
          firstBreed?.id ?? item.breed1Id,
          secondBreed?.id ?? item.breed2Id,
        ),
      ),
    );
  }

  Future<void> _openComparisonViewer(
    BuildContext context,
    String title,
    String? firstBreedId,
    String? secondBreedId,
  ) async {
    final navigator = Navigator.of(context);

    try {
      final comparisonResult = await sl<ComparisonRepository>()
          .getUnlockedReport(
            item.breed1,
            item.breed2,
            breed1Id: firstBreedId,
            breed2Id: secondBreedId,
          );
      if (!context.mounted) return;
      if (comparisonResult == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.errorGeneric)),
        );
        return;
      }

      await navigator.push<void>(
        MaterialPageRoute(
          settings: const RouteSettings(name: 'ComparisonReportScreen'),
          builder: (_) => ComparisonReportScreen(
            title: title,
            markdownContent: comparisonResult.markdownContent,
          ),
        ),
      );
    } on Exception {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.errorGeneric)),
      );
    }
  }

  Breed? _findBreed(List<Breed>? breeds, String? id, String savedName) {
    if (breeds == null) return null;
    final normalizedName = savedName.trim().toLowerCase();
    for (final breed in breeds) {
      if (id != null && breed.id == id) return breed;
    }
    for (final breed in breeds) {
      if (breed.apiBreedKey.toLowerCase() == normalizedName ||
          breed.name.toLowerCase() == normalizedName) {
        return breed;
      }
    }
    return null;
  }

  String _formatDate(BuildContext context, DateTime date) {
    return DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date);
  }
}
