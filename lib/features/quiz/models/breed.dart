import 'package:dogality/features/quiz/models/breed_specs.dart';
import 'package:equatable/equatable.dart';

class Breed extends Equatable {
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

  @override
  List<Object?> get props => [
    id,
    name,
    apiBreedKey,
    specs,
    description,
    tags,
  ];

  Breed copyWith({
    String? id,
    String? name,
    String? apiBreedKey,
    BreedSpecs? specs,
    String? description,
    List<String>? tags,
  }) => Breed(
    id: id ?? this.id,
    name: name ?? this.name,
    apiBreedKey: apiBreedKey ?? this.apiBreedKey,
    specs: specs ?? this.specs,
    description: description ?? this.description,
    tags: tags ?? this.tags,
  );

  factory Breed.fromJson(Map<String, dynamic> json) => Breed(
    id: json['id'] as String? ?? 'unknown',
    name: json['name'] as String? ?? 'Unknown Breed',
    apiBreedKey:
        json['api_breed_key'] as String? ?? json['id'] as String? ?? '',
    specs: BreedSpecs.fromJson(
      json['specs'] as Map<String, dynamic>? ?? {},
    ),
    description: json['description'] as String? ?? '',
    tags:
        (json['tags'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'api_breed_key': apiBreedKey,
    'specs': specs.toJson(),
    'description': description,
    'tags': tags,
  };
}
