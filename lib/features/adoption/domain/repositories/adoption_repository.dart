import 'dart:io';

import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/domain/entities/shelter.dart';

abstract class AdoptionRepository {
  Future<Result<AppFailure, List<AdoptionOffer>>> getOffers(
    AdoptionFilter filter, {
    String? cursor,
  });

  Future<Result<AdoptionOffer, AppFailure>> getOffer(String id);

  Future<Result<List<AdoptionOffer>, AppFailure>> getOffersForBreedTag(
    String breedTag, {
    int limit = 5,
  });

  Future<Result<void, AppFailure>> createOffer(AdoptionOfferDraft draft);

  Future<Result<void, AppFailure>> updateOfferStatus(
    String id,
    AdoptionStatus status,
  );

  Future<Result<String, AppFailure>> uploadPhoto(
    String shelterId,
    String offerId,
    File file,
  );

  Future<Result<Shelter, AppFailure>> getShelter(String shelterId);
}

class AdoptionOfferDraft {
  const AdoptionOfferDraft({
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
    this.healthNotes,
    this.description,
  });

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
}
