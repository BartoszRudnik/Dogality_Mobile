import 'package:dogality/features/quiz/domain/entities/breed.dart';

abstract class BreedsRepository {
  Future<List<Breed>> getBreeds();
  Future<Breed?> getBreedById(String id);
}
