import 'package:dogality/features/quiz/data/models/breed_specs_model.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';

class BreedModel extends Breed {
  const BreedModel({
    required super.id,
    required super.name,
    required super.apiBreedKey,
    required super.specs,
    required super.description,
    required super.tags,
    required super.imageUrlEndpoint,
    super.searchAliases,
  });

  factory BreedModel.fromJson(Map<String, dynamic> json) {
    return BreedModel(
      id: json['id'] as String? ?? 'unknown',
      name: json['name'] as String? ?? 'Unknown',
      apiBreedKey: json['api_breed_key'] as String? ?? '',
      specs: BreedSpecsModel.fromJson(
        json['specs'] as Map<String, dynamic>? ?? {},
      ),
      description: json['description'] as String? ?? '',
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ??
          [],
      imageUrlEndpoint: json['image_url_endpoint'] as String? ?? '',
      searchAliases:
          (json['search_aliases'] as List<dynamic>?)
              ?.map((alias) => alias.toString())
              .toList() ??
          const [],
    );
  }
}
