import 'dart:convert';

import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source.dart';
import 'package:dogality/features/quiz/data/models/breed_model.dart';
import 'package:flutter/services.dart';

class BreedsLocalDataSourceImpl implements BreedsLocalDataSource {
  @override
  Future<List<BreedModel>> loadBreeds() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/json/breeds_data.json',
      );
      final jsonList = jsonDecode(jsonString) as List<dynamic>;

      return jsonList
          .map((item) => BreedModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to load breeds data: $e');
    }
  }
}
