import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/explore/domain/repositories/comparison_repository.dart';
import 'package:dogality/features/explore/presentation/screen/comparison_report_screen.dart';
import 'package:dogality/features/history/domain/entities/unlocked_comparison_item.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ComparisonCard extends StatelessWidget {
  const ComparisonCard({
    required this.item,
    super.key,
  });

  final UnlockedComparisonItem item;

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
            color: Colors.purple.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.compare_arrows, color: Colors.purple),
        ),
        title: Text(
          '${item.breed1} vs ${item.breed2}',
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
        onTap: () => _openComparisonViewer(context, item.breed1, item.breed2),
      ),
    );
  }

  Future<void> _openComparisonViewer(
    BuildContext context,
    String breed1,
    String breed2,
  ) async {
    final navigator = Navigator.of(context);

    final comparisonResult = await sl<ComparisonRepository>().getUnlockedReport(
      breed1,
      breed2,
    );

    await navigator.push<void>(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'ComparisonReportScreen'),
        builder: (_) => ComparisonReportScreen(
          title: '$breed1 vs $breed2',
          markdownContent: comparisonResult!.markdownContent,
        ),
      ),
    );
  }

  String _formatDate(BuildContext context, DateTime date) {
    return DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date);
  }
}
