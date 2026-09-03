import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';

class BreedsRepositoryImpl implements BreedsRepository {
  BreedsRepositoryImpl({
    required this.dataSource,
  });

  final BreedsLocalDataSource dataSource;

  final Map<String, List<Breed>> _memoryCacheByLocale = {};

  @override
  Future<List<Breed>> getBreeds() async {
    final locale = dataSource.contentLocale;
    final cached = _memoryCacheByLocale[locale];
    if (cached != null) {
      return cached;
    }

    final models = await dataSource.loadBreeds();

    _memoryCacheByLocale[locale] = models;
    return models;
  }

  @override
  Future<Breed?> getBreedById(String id) async {
    final list = await getBreeds();

    for (final breed in list) {
      if (breed.id == id) return breed;
    }

    return null;
  }
}
