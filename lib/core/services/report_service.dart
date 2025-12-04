import 'package:cloud_functions/cloud_functions.dart';

class ReportService {
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  Future<Map<String, dynamic>> generateReport({
    required String breedName,
    required String breedId,
  }) async {
    try {
      final result = await _functions
          .httpsCallable('generateBreedReport')
          .call<Map<String, dynamic>>({
            'breedName': breedName,
            'breedId': breedId,
          });

      return Map<String, dynamic>.from(
        result.data['report'] as Map<String, dynamic>,
      );
    } catch (_) {
      rethrow;
    }
  }
}
