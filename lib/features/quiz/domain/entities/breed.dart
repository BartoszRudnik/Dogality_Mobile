import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';

class Breed {
  const Breed({
    required this.id,
    required this.name,
    required this.apiBreedKey,
    required this.specs,
    required this.description,
    required this.tags,
    required this.imageUrlEndpoint,
  });

  final String id;
  final String name;
  final String apiBreedKey;
  final BreedSpecs specs;
  final String description;
  final List<String> tags;
  final String imageUrlEndpoint;
}
