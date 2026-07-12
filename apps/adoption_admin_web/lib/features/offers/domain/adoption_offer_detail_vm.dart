import 'package:equatable/equatable.dart';

class AdoptionOfferDetailVm extends Equatable {
  const AdoptionOfferDetailVm({
    required this.id,
    required this.shelterId,
    required this.dogName,
    required this.breedTags,
    required this.ageYears,
    required this.ageMonths,
    required this.size,
    required this.sex,
    required this.city,
    required this.region,
    required this.temperamentTags,
    required this.photos,
    required this.status,
    required this.createdAt,
    required this.createdAtLabel,
    required this.updatedAtLabel,
    this.description,
    this.healthNotes,
  });

  final String id;
  final String shelterId;
  final String dogName;
  final List<String> breedTags;
  final int ageYears;
  final int ageMonths;
  final String size;
  final String sex;
  final String city;
  final String region;
  final List<String> temperamentTags;
  final List<String> photos;
  final String status;
  final DateTime? createdAt;
  final String createdAtLabel;
  final String updatedAtLabel;
  final String? description;
  final String? healthNotes;

  String? get primaryPhoto => photos.isNotEmpty ? photos.first : null;

  @override
  List<Object?> get props => [
        id,
        shelterId,
        dogName,
        breedTags,
        ageYears,
        ageMonths,
        size,
        sex,
        city,
        region,
        temperamentTags,
        photos,
        status,
        createdAt,
        createdAtLabel,
        updatedAtLabel,
        description,
        healthNotes,
      ];
}
