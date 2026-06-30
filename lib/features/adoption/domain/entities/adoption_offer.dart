import 'package:dogality/features/adoption/domain/entities/shelter.dart';
import 'package:equatable/equatable.dart';

enum AdoptionStatus { active, reserved, adopted, hidden }

enum DogSize { small, medium, large, giant }

enum DogSex { male, female, unknown }

class AdoptionOffer extends Equatable {
  const AdoptionOffer({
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
    required this.updatedAt,
    this.healthNotes,
    this.description,
    this.shelter,
  });

  final String id;
  final String shelterId;
  final String dogName;
  final List<String> breedTags;
  final int ageYears;
  final int ageMonths;
  final DogSize size;
  final DogSex sex;
  final String city;
  final String region;
  final List<String> temperamentTags;
  final String? healthNotes;
  final String? description;
  final List<String> photos;
  final AdoptionStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Shelter? shelter;

  String? get primaryPhoto => photos.isNotEmpty ? photos.first : null;
  bool get isAvailable => status == AdoptionStatus.active || status == AdoptionStatus.reserved;

  AdoptionOffer copyWithShelter(Shelter shelter) {
    return AdoptionOffer(
      id: id,
      shelterId: shelterId,
      dogName: dogName,
      breedTags: breedTags,
      ageYears: ageYears,
      ageMonths: ageMonths,
      size: size,
      sex: sex,
      city: city,
      region: region,
      temperamentTags: temperamentTags,
      photos: photos,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
      healthNotes: healthNotes,
      description: description,
      shelter: shelter,
    );
  }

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
    healthNotes,
    description,
    photos,
    status,
    createdAt,
    updatedAt,
    shelter,
  ];
}
