import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:equatable/equatable.dart';

const _unset = Object();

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
    Object? city = _unset,
    Object? region = _unset,
    Object? breedTag = _unset,
    Object? size = _unset,
    Object? maxAgeYears = _unset,
    List<String>? temperamentTags,
  }) {
    return AdoptionFilter(
      city: identical(city, _unset) ? this.city : city as String?,
      region: identical(region, _unset) ? this.region : region as String?,
      breedTag: identical(breedTag, _unset) ? this.breedTag : breedTag as String?,
      size: identical(size, _unset) ? this.size : size as DogSize?,
      maxAgeYears: identical(maxAgeYears, _unset) ? this.maxAgeYears : maxAgeYears as int?,
      temperamentTags: temperamentTags ?? this.temperamentTags,
    );
  }

  @override
  List<Object?> get props => [
    city,
    region,
    breedTag,
    size,
    maxAgeYears,
    temperamentTags,
  ];
}
