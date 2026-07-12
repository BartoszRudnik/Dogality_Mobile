import 'dart:io';

import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/adoption/data/datasources/adoption_remote_datasource.dart';
import 'package:dogality/features/adoption/data/datasources/shelters_remote_datasource.dart';
import 'package:dogality/features/adoption/data/models/adoption_filter_model.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_offer.dart';
import 'package:dogality/features/adoption/domain/entities/shelter.dart';
import 'package:dogality/features/adoption/domain/repositories/adoption_repository.dart';

class AdoptionRepositoryImpl implements AdoptionRepository {
  AdoptionRepositoryImpl({
    required AdoptionRemoteDataSource adoptionDataSource,
    required SheltersRemoteDataSource sheltersDataSource,
  }) : _adoptionDs = adoptionDataSource,
       _sheltersDs = sheltersDataSource;

  final AdoptionRemoteDataSource _adoptionDs;
  final SheltersRemoteDataSource _sheltersDs;

  @override
  Future<Result<List<AdoptionOffer>, AppFailure>> getOffers(
    AdoptionFilter filter, {
    String? cursor,
  }) async {
    try {
      final models = await _adoptionDs.fetchOffers(
        AdoptionFilterModel(filter),
        cursor: cursor,
      );

      final filtered = _applyTemperamentFilter(
        models,
        filter.temperamentTags,
      );

      return Success(filtered);
    } on Exception catch (e) {
      return Failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<AdoptionOffer, AppFailure>> getOffer(String id) async {
    try {
      final model = await _adoptionDs.fetchOfferById(id);

      Shelter? shelter;
      try {
        shelter = await _sheltersDs.fetchShelter(model.shelterId);
      } on Exception catch (_) {}

      final withShelter = _attachShelter(model, shelter);
      return Success(withShelter);
    } on Exception catch (e) {
      return Failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<AdoptionOffer>, AppFailure>> getOffersForBreedTag(
    String breedTag, {
    int limit = 5,
  }) async {
    try {
      final models = await _adoptionDs.fetchOffersForBreedTag(
        breedTag,
        limit: limit,
      );
      return Success(models);
    } on Exception catch (e) {
      return Failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void, AppFailure>> createOffer(AdoptionOfferDraft draft) async {
    try {
      final now = DateTime.now();
      await _adoptionDs.createOffer({
        'shelterId': draft.shelterId,
        'dogName': draft.dogName,
        'breedTags': draft.breedTags,
        'ageYears': draft.ageYears,
        'ageMonths': draft.ageMonths,
        'size': draft.size.name,
        'sex': draft.sex.name,
        'city': draft.city,
        'region': draft.region,
        'temperamentTags': draft.temperamentTags,
        if (draft.healthNotes != null) 'healthNotes': draft.healthNotes,
        if (draft.description != null) 'description': draft.description,
        'photos': <String>[],
        'status': AdoptionStatus.active.name,
        'createdAt': now,
        'updatedAt': now,
      });
      return const Success(null);
    } on Exception catch (e) {
      return Failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void, AppFailure>> updateOfferStatus(
    String id,
    AdoptionStatus status,
  ) async {
    try {
      await _adoptionDs.updateOfferStatus(id, status.name);
      return const Success(null);
    } on Exception catch (e) {
      return Failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<String, AppFailure>> uploadPhoto(
    String shelterId,
    String offerId,
    File file,
  ) async {
    try {
      final url = await _adoptionDs.uploadPhoto(shelterId, offerId, file);
      return Success(url);
    } on Exception catch (e) {
      return Failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Shelter, AppFailure>> getShelter(String shelterId) async {
    try {
      final model = await _sheltersDs.fetchShelter(shelterId);
      return Success(model);
    } on Exception catch (e) {
      return Failure(ServerFailure(e.toString()));
    }
  }

  List<AdoptionOffer> _applyTemperamentFilter(
    List<AdoptionOffer> offers,
    List<String> selectedTags,
  ) {
    if (selectedTags.isEmpty) return offers;

    final normalizedSelected = selectedTags.map((tag) => tag.trim().toLowerCase()).toSet();

    return offers.where((offer) {
      final offerTags = offer.temperamentTags.map((tag) => tag.trim().toLowerCase()).toSet();

      return offerTags.any(normalizedSelected.contains);
    }).toList();
  }

  AdoptionOffer _attachShelter(AdoptionOffer offer, Shelter? shelter) {
    if (shelter == null) return offer;
    return offer.copyWithShelter(shelter);
  }
}
