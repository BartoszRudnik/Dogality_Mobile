import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';

class AdoptionFilterModel {
  const AdoptionFilterModel(this.filter);

  final AdoptionFilter filter;

  Map<String, dynamic> toQueryParams() => {
    if (filter.city != null) 'city': filter.city,
    if (filter.region != null) 'region': filter.region,
    if (filter.breedTag != null) 'breedTag': filter.breedTag,
    if (filter.size != null) 'size': filter.size!.name,
    if (filter.maxAgeYears != null) 'maxAgeYears': filter.maxAgeYears,
  };
}
