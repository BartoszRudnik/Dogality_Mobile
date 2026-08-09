import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/features/explore/data/datasources/comparison_data_source.dart';

class ComparisonRemoteDataSource implements ComparisonDataSource {
  ComparisonRemoteDataSource({required FirebaseFunctions functions})
    : _functions = functions;

  final FirebaseFunctions _functions;

  @override
  Future<Map<String, dynamic>> compareBreeds(
    String breed1,
    String breed2,
  ) async {
    try {
      final result = await _functions
          .httpsCallable(
            'compareBreeds',
          )
          .call<Map<String, dynamic>>({
            'breed1': breed1,
            'breed2': breed2,
          });

      return Map<String, dynamic>.from(result.data);
    } on Exception catch (_) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>?> fetchUnlockedComparison(
    String breed1,
    String breed2,
  ) async {
    try {
      final result = await _functions
          .httpsCallable('getUnlockedComparison')
          .call<Map<String, dynamic>>({
            'breed1': breed1,
            'breed2': breed2,
          });
      return Map<String, dynamic>.from(result.data);
    } on FirebaseFunctionsException catch (error) {
      if (error.code == 'permission-denied' ||
          error.code == 'not-found' ||
          error.code == 'unauthenticated') {
        return null;
      }
      rethrow;
    } on Exception catch (_) {
      return null;
    }
  }
}
