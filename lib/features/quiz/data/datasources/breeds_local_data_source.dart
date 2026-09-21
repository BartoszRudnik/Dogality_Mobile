import 'package:dogality/features/quiz/data/models/breed_model.dart';

abstract interface class BreedsLocalDataSource {
  String get contentLocale;

  Future<List<BreedModel>> loadBreeds();
}
