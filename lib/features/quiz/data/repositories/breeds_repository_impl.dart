import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';

class BreedsRepositoryImpl implements BreedsRepository {
  BreedsRepositoryImpl({
    required this.dataSource,
  });

  final BreedsLocalDataSource dataSource;

  List<Breed>? _memoryCache;

  @override
  Future<List<Breed>> getBreeds() async {
    if (_memoryCache != null) {
      return _memoryCache!;
    }

    final models = await dataSource.loadBreeds();

    _memoryCache = models;
    return models;
  }

  @override
  Future<Breed?> getBreedById(String id) async {
    final list = await getBreeds();

    try {
      return list.firstWhere((element) => element.id == id);
    } on Exception catch (_) {
      return null;
    }
  }
}
