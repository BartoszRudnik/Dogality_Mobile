import 'package:dogality/features/quiz/data/models/breed_model.dart';

abstract interface class BreedsLocalDataSource {
  Future<List<BreedModel>> loadBreeds();
}
