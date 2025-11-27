import 'package:dogality/features/quiz/data/models/breed_model.dart';

abstract class BreedsLocalDataSource {
  Future<List<BreedModel>> loadBreeds();
}
