import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/explore/data/datasources/comparison_data_source.dart';
import 'package:dogality/features/explore/data/models/comparison_result_model.dart';
import 'package:dogality/features/explore/domain/repositories/comparison_repository.dart';

class ComparisonRepositoryImpl implements ComparisonRepository {
  ComparisonRepositoryImpl({
    required ComparisonDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final ComparisonDataSource _remoteDataSource;

  @override
  Future<Result<ComparisonResultModel, AppFailure>> getComparison(
    String breed1,
    String breed2,
  ) async {
    try {
      final resultData = await _remoteDataSource.compareBreeds(
        breed1,
        breed2,
      );

      final model = ComparisonResultModel.fromMap(resultData);

      return Success(model);
    } on FirebaseFunctionsException catch (e) {
      switch (e.code) {
        case 'unauthenticated':
          return const Failure(AuthFailure());
        case 'resource-exhausted':
          return const Failure(QuotaFailure());
        case 'deadline-exceeded':
          return const Failure(ServerFailure('Server timeout. Try again.'));
        case 'unavailable':
          return const Failure(NetworkFailure());
        default:
          return Failure(ServerFailure(e.message ?? 'Unknown error'));
      }
    } on Exception catch (e) {
      return Failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<ComparisonResultModel?> getUnlockedReport(
    String breed1,
    String breed2,
  ) async {
    final sorted = [breed1, breed2]..sort();
    final docId = '${sorted[0]}_vs_${sorted[1]}'.toLowerCase().replaceAll(
      RegExp(r'\s+'),
      '_',
    );

    final isUnlocked = await _remoteDataSource.checkIfUnlocked(docId);

    if (!isUnlocked) return null;

    final data = await _remoteDataSource.fetchGlobalComparison(docId);

    if (data != null) {
      return ComparisonResultModel(
        markdownContent: data['markdown'] as String? ?? '',
        source: 'cache_local',
      );
    }

    return null;
  }
}
