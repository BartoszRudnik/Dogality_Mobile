import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';

class Breed {
  final String id;
  final String name;
  final String apiBreedKey;
  final BreedSpecs specs;
  final String description;
  final List<String> tags;

  const Breed({
    required this.id,
    required this.name,
    required this.apiBreedKey,
    required this.specs,
    required this.description,
    required this.tags,
  });

  String get imageUrlEndpoint =>
      'https://dog.ceo/api/breed/$apiBreedKey/images/random';
}
