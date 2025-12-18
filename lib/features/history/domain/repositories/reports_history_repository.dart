import 'package:dogality/features/history/domain/entities/unlocked_comparison_item.dart';
import 'package:dogality/features/history/domain/entities/unlocked_report_item.dart';

abstract class ReportsHistoryRepository {
  Future<List<UnlockedReportItem>> getUnlockedBreedReports();
  Future<List<UnlockedComparisonItem>> getUnlockedComparisons();
}
