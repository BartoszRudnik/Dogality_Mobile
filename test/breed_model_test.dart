import 'package:dogality/features/quiz/data/models/breed_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'parses localized search aliases without requiring them in base data',
    () {
      final breed = BreedModel.fromJson({
        'id': 'norwich',
        'name': 'Norwich Terrier',
        'search_aliases': ['norwich terrier', 'terier norwich'],
        'specs': <String, dynamic>{},
      });

      expect(breed.searchAliases, ['norwich terrier', 'terier norwich']);
    },
  );

  test(
    'defaults search aliases to an empty list for existing catalog entries',
    () {
      final breed = BreedModel.fromJson({
        'id': 'norwich',
        'name': 'Norwich Terrier',
        'specs': <String, dynamic>{},
      });

      expect(breed.searchAliases, isEmpty);
    },
  );
}
