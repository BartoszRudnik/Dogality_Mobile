import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/domain/entities/shelter.dart';

class AdoptionOfferModel extends AdoptionOffer {
  const AdoptionOfferModel({
    required super.id,
    required super.shelterId,
    required super.dogName,
    required super.breedTags,
    required super.ageYears,
    required super.ageMonths,
    required super.size,
    required super.sex,
    required super.city,
    required super.region,
    required super.temperamentTags,
    required super.photos,
    required super.status,
    required super.createdAt,
    required super.updatedAt,
    super.healthNotes,
    super.description,
    super.shelter,
  });

  factory AdoptionOfferModel.fromFirestore(
    DocumentSnapshot doc, {
    Shelter? shelter,
  }) {
    final d = doc.data()! as Map<String, dynamic>;
    return AdoptionOfferModel(
      id: doc.id,
      shelterId: d['shelterId'] as String,
      dogName: d['dogName'] as String,
      breedTags: List<String>.from(d['breedTags'] as List? ?? []),
      ageYears: (d['ageYears'] as num).toInt(),
      ageMonths: (d['ageMonths'] as num).toInt(),
      size: _sizeFromString(d['size'] as String),
      sex: _sexFromString(d['sex'] as String),
      city: d['city'] as String,
      region: d['region'] as String,
      temperamentTags: List<String>.from(d['temperamentTags'] as List? ?? []),
      healthNotes: d['healthNotes'] as String?,
      description: d['description'] as String?,
      photos: List<String>.from(d['photos'] as List? ?? []),
      status: _statusFromString(d['status'] as String),
      createdAt: (d['createdAt'] as Timestamp).toDate(),
      updatedAt: (d['updatedAt'] as Timestamp).toDate(),
      shelter: shelter,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'shelterId': shelterId,
    'dogName': dogName,
    'breedTags': breedTags,
    'ageYears': ageYears,
    'ageMonths': ageMonths,
    'size': size.name,
    'sex': sex.name,
    'city': city,
    'region': region,
    'temperamentTags': temperamentTags,
    if (healthNotes != null) 'healthNotes': healthNotes,
    if (description != null) 'description': description,
    'photos': photos,
    'status': status.name,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  static DogSize _sizeFromString(String v) =>
      DogSize.values.firstWhere((e) => e.name == v, orElse: () => DogSize.medium);

  static DogSex _sexFromString(String v) => DogSex.values.firstWhere((e) => e.name == v, orElse: () => DogSex.unknown);

  static AdoptionStatus _statusFromString(String v) => AdoptionStatus.values.firstWhere(
    (e) => e.name == v,
    orElse: () => AdoptionStatus.hidden,
  );
}
