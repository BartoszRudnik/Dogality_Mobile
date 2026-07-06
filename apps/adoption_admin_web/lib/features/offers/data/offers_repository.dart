import 'package:adoption_admin_web/features/offers/domain/adoption_offer_vm.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'offers_remote_data_source.dart';

class OffersRepository {
  OffersRepository(this._remoteDataSource);

  final OffersRemoteDataSource _remoteDataSource;

  Future<List<AdoptionOfferVm>> getShelterOffers(String shelterId) async {
    final items = await _remoteDataSource.fetchShelterOffers(shelterId);

    return items.map(_mapToVm).toList();
  }

  Future<void> createOffer({
    required String shelterId,
    required String dogName,
    required List<String> breedTags,
    required int ageYears,
    required int ageMonths,
    required String size,
    required String sex,
    required String city,
    required String region,
    required List<String> temperamentTags,
    String? description,
    String? healthNotes,
  }) async {
    final now = DateTime.now();

    await _remoteDataSource.createOffer({
      'shelterId': shelterId,
      'dogName': dogName,
      'breedTags': breedTags,
      'ageYears': ageYears,
      'ageMonths': ageMonths,
      'size': size,
      'sex': sex,
      'city': city,
      'region': region,
      'temperamentTags': temperamentTags,
      if (description != null && description.trim().isNotEmpty) 'description': description.trim(),
      if (healthNotes != null && healthNotes.trim().isNotEmpty) 'healthNotes': healthNotes.trim(),
      'photos': <String>[],
      'status': 'active',
      'createdAt': Timestamp.fromDate(now),
      'updatedAt': Timestamp.fromDate(now),
    });
  }

  Future<void> updateOfferStatus({
    required String offerId,
    required String status,
  }) {
    return _remoteDataSource.updateOfferStatus(
      offerId: offerId,
      status: status,
    );
  }

  AdoptionOfferVm _mapToVm(Map<String, dynamic> json) {
    final createdAt = json['createdAt'];
    final createdAtLabel = createdAt is Timestamp ? createdAt.toDate().toLocal().toString() : 'Unknown date';

    final photos = List<String>.from(json['photos'] as List? ?? const []);

    return AdoptionOfferVm(
      id: json['id'] as String,
      dogName: json['dogName'] as String? ?? 'Unnamed dog',
      city: json['city'] as String? ?? '',
      region: json['region'] as String? ?? '',
      status: json['status'] as String? ?? 'hidden',
      createdAtLabel: createdAtLabel,
      photoCount: photos.length,
      photoUrl: photos.isNotEmpty ? photos.first : null,
    );
  }
}
