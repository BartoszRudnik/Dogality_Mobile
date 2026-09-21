import 'dart:convert';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source.dart';
import 'package:dogality/features/quiz/data/models/breed_model.dart';
import 'package:flutter/services.dart';

class BreedsLocalDataSourceImpl implements BreedsLocalDataSource {
  BreedsLocalDataSourceImpl({
    required String Function() contentLanguageCode,
    AnalyticsService? analyticsService,
  }) : _contentLanguageCode = contentLanguageCode,
       _analyticsService = analyticsService;

  final String Function() _contentLanguageCode;
  final AnalyticsService? _analyticsService;

  @override
  String get contentLocale => _contentLanguageCode();

  @override
  Future<List<BreedModel>> loadBreeds() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/json/breeds_data.json',
      );
      final jsonList = jsonDecode(jsonString) as List<dynamic>;
      final localizedContent = await _loadLocalizedContent(contentLocale);

      return jsonList.map((item) {
        final breed = Map<String, dynamic>.from(item as Map);
        final localized = localizedContent[breed['id']];
        if (localized is Map<String, dynamic>) {
          breed.addAll(localized);
        }
        return BreedModel.fromJson(breed);
      }).toList();
    } catch (e) {
      throw Exception('Failed to load breeds data: $e');
    }
  }

  Future<Map<String, dynamic>> _loadLocalizedContent(String locale) async {
    if (locale == 'en') {
      _analyticsService
          ?.logLocalizedContentLoaded(
            contentType: 'breed_catalog',
            locale: locale,
            source: 'base_catalog',
          )
          .ignore();
      return const {};
    }
    try {
      final jsonString = await rootBundle.loadString(
        'assets/i18n/breeds/$locale.json',
      );
      final catalog = Map<String, dynamic>.from(jsonDecode(jsonString) as Map);
      _analyticsService
          ?.logLocalizedContentLoaded(
            contentType: 'breed_catalog',
            locale: locale,
            source: 'localized_asset',
          )
          .ignore();
      return catalog;
    } on Object {
      _analyticsService
          ?.logLocalizedContentMissing(
            contentType: 'breed_catalog',
            locale: locale,
          )
          .ignore();
      return const {};
    }
  }
}
