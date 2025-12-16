import 'package:cloud_functions/cloud_functions.dart';

abstract class ComparisonRemoteDataSource {
  Future<Map<String, dynamic>> compareBreeds(String breed1, String breed2);
}

class ComparisonRemoteDataSourceImpl implements ComparisonRemoteDataSource {
  ComparisonRemoteDataSourceImpl({FirebaseFunctions? functions})
    : _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFunctions _functions;

  @override
  Future<Map<String, dynamic>> compareBreeds(
    String breed1,
    String breed2,
  ) async {
    try {
      final callable = _functions.httpsCallable('compareBreeds');

      final result = await callable.call<Map<String, dynamic>>({
        'breed1': breed1,
        'breed2': breed2,
      });

      return Map<String, dynamic>.from(result.data);
    } catch (e) {
      rethrow;
    }
  }
}
