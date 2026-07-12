import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/adoption/data/models/adoption_filter_model.dart';
import 'package:dogality/features/adoption/data/models/adoption_offer_model.dart';
import 'package:firebase_storage/firebase_storage.dart';

abstract class AdoptionRemoteDataSource {
  Future<List<AdoptionOfferModel>> fetchOffers(
    AdoptionFilterModel filter, {
    String? cursor,
    int pageSize = 20,
  });

  Future<AdoptionOfferModel> fetchOfferById(String id);

  Future<List<AdoptionOfferModel>> fetchOffersForBreedTag(
    String breedTag, {
    int limit = 5,
  });

  Future<void> createOffer(Map<String, dynamic> data);

  Future<void> updateOfferStatus(String id, String status);

  Future<String> uploadPhoto(String shelterId, String offerId, File file);
}

class AdoptionRemoteDataSourceImpl implements AdoptionRemoteDataSource {
  AdoptionRemoteDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseStorage storage,
  }) : _firestore = firestore,
       _storage = storage;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  static const _collection = 'adoption_offers';
  static const _activeStatuses = ['active', 'reserved'];

  @override
  Future<List<AdoptionOfferModel>> fetchOffers(
    AdoptionFilterModel filter, {
    String? cursor,
    int pageSize = 20,
  }) async {
    Query query = _firestore
        .collection(_collection)
        .where('status', whereIn: _activeStatuses)
        .orderBy('createdAt', descending: true)
        .limit(pageSize);

    final params = filter.toQueryParams();

    if (params['city'] != null) {
      query = query.where('city', isEqualTo: params['city']);
    }
    if (params['region'] != null) {
      query = query.where('region', isEqualTo: params['region']);
    }
    if (params['size'] != null) {
      query = query.where('size', isEqualTo: params['size']);
    }
    if (params['breedTag'] != null) {
      query = query.where('breedTags', arrayContains: params['breedTag']);
    }
    if (params['maxAgeYears'] != null) {
      query = query.where('ageYears', isLessThanOrEqualTo: params['maxAgeYears']);
    }

    if (cursor != null) {
      final lastDoc = await _firestore.collection(_collection).doc(cursor).get();
      query = query.startAfterDocument(lastDoc);
    }

    final snapshot = await query.get();
    return snapshot.docs.map(AdoptionOfferModel.fromFirestore).toList();
  }

  @override
  Future<AdoptionOfferModel> fetchOfferById(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (!doc.exists) throw Exception('Offer $id not found');
    return AdoptionOfferModel.fromFirestore(doc);
  }

  @override
  Future<List<AdoptionOfferModel>> fetchOffersForBreedTag(
    String breedTag, {
    int limit = 5,
  }) async {
    final snapshot = await _firestore
        .collection(_collection)
        .where('status', whereIn: _activeStatuses)
        .where('breedTags', arrayContains: breedTag)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();

    return snapshot.docs.map(AdoptionOfferModel.fromFirestore).toList();
  }

  @override
  Future<void> createOffer(Map<String, dynamic> data) async {
    await _firestore.collection(_collection).add(data);
  }

  @override
  Future<void> updateOfferStatus(String id, String status) async {
    await _firestore.collection(_collection).doc(id).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<String> uploadPhoto(String shelterId, String offerId, File file) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final ref = _storage.ref('adoption_photos/$shelterId/$offerId/${timestamp}_0.jpg');
    final task = await ref.putFile(
      file,
      SettableMetadata(contentType: 'image/jpeg'),
    );
    return task.ref.getDownloadURL();
  }
}
