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

  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}
