import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:equatable/equatable.dart';

class AdoptionFilter extends Equatable {
  const AdoptionFilter({
    this.city,
    this.region,
    this.breedTag,
    this.size,
    this.maxAgeYears,
    this.temperamentTags = const [],
  });

  const AdoptionFilter.empty() : this();

  factory AdoptionFilter.fromBreedTag(String breedTag) => AdoptionFilter(breedTag: breedTag);

  final String? city;
  final String? region;
  final String? breedTag;
  final DogSize? size;
  final int? maxAgeYears;
  final List<String> temperamentTags;

  bool get isEmpty =>
      city == null &&
      region == null &&
      breedTag == null &&
      size == null &&
      maxAgeYears == null &&
      temperamentTags.isEmpty;

  AdoptionFilter copyWith({
    String? city,
    String? region,
    String? breedTag,
    DogSize? size,
    int? maxAgeYears,
    List<String>? temperamentTags,
  }) {
    return AdoptionFilter(
      city: city ?? this.city,
      region: region ?? this.region,
      breedTag: breedTag ?? this.breedTag,
      size: size ?? this.size,
      maxAgeYears: maxAgeYears ?? this.maxAgeYears,
      temperamentTags: temperamentTags ?? this.temperamentTags,
    );
  }

  @override
  List<Object?> get props => [city, region, breedTag, size, maxAgeYears, temperamentTags];
}
