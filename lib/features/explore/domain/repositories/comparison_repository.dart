import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/explore/data/models/comparison_result_model.dart';

abstract class ComparisonRepository {
  Future<Result<ComparisonResultModel, AppFailure>> getComparison(
    String breed1,
    String breed2, {
    String? breed1Id,
    String? breed2Id,
  });
  Future<ComparisonResultModel?> getUnlockedReport(
    String breed1,
    String breed2, {
    String? breed1Id,
    String? breed2Id,
  });
}
