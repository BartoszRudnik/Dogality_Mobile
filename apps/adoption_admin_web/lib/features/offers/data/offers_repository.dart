import 'package:adoption_admin_web/features/offers/domain/adoption_offer_detail_vm.dart';
import 'package:adoption_admin_web/features/offers/domain/adoption_offer_vm.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'offers_remote_data_source.dart';

class OffersRepository {
  OffersRepository(this._remoteDataSource);

  final OffersRemoteDataSource _remoteDataSource;

  Future<List<AdoptionOfferVm>> getShelterOffers(String shelterId) async {
    final items = await _remoteDataSource.fetchShelterOffers(shelterId);
    return items.map(_mapToListVm).toList();
  }

  Future<AdoptionOfferDetailVm> getOfferById(String offerId) async {
    final json = await _remoteDataSource.fetchOfferById(offerId);
    return _mapToDetailVm(json);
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

  Future<void> updateOfferPhotos({
    required String offerId,
    required List<String> photos,
  }) {
    return _remoteDataSource.updateOfferPhotos(
      offerId: offerId,
      photos: photos,
    );
  }

  Future<void> setPrimaryPhoto({
    required String offerId,
    required List<String> currentPhotos,
    required int index,
  }) async {
    if (index <= 0 || index >= currentPhotos.length) return;

    final updated = [...currentPhotos];
    final selected = updated.removeAt(index);
    updated.insert(0, selected);

    await updateOfferPhotos(
      offerId: offerId,
      photos: updated,
    );
  }

  Future<void> movePhotoLeft({
    required String offerId,
    required List<String> currentPhotos,
    required int index,
  }) async {
    if (index <= 0 || index >= currentPhotos.length) return;

    final updated = [...currentPhotos];
    final temp = updated[index - 1];
    updated[index - 1] = updated[index];
    updated[index] = temp;

    await updateOfferPhotos(
      offerId: offerId,
      photos: updated,
    );
  }

  Future<void> movePhotoRight({
    required String offerId,
    required List<String> currentPhotos,
    required int index,
  }) async {
    if (index < 0 || index >= currentPhotos.length - 1) return;

    final updated = [...currentPhotos];
    final temp = updated[index + 1];
    updated[index + 1] = updated[index];
    updated[index] = temp;

    await updateOfferPhotos(
      offerId: offerId,
      photos: updated,
    );
  }

  Future<void> removePhoto({
    required String offerId,
    required List<String> currentPhotos,
    required int index,
  }) async {
    if (index < 0 || index >= currentPhotos.length) return;

    final updated = [...currentPhotos]..removeAt(index);

    await updateOfferPhotos(
      offerId: offerId,
      photos: updated,
    );
  }

  AdoptionOfferVm _mapToListVm(Map<String, dynamic> json) {
    final createdAtValue = json['createdAt'];
    final createdAt = createdAtValue is Timestamp ? createdAtValue.toDate().toLocal() : null;

    final createdAtLabel = createdAt != null ? createdAt.toString() : 'Unknown date';

    final photos = List<String>.from(json['photos'] as List? ?? const []);

    return AdoptionOfferVm(
      id: json['id'] as String,
      dogName: json['dogName'] as String? ?? 'Unnamed dog',
      city: json['city'] as String? ?? '',
      region: json['region'] as String? ?? '',
      status: json['status'] as String? ?? 'hidden',
      createdAt: createdAt,
      createdAtLabel: createdAtLabel,
      photoCount: photos.length,
      photoUrl: photos.isNotEmpty ? photos.first : null,
    );
  }

  AdoptionOfferDetailVm _mapToDetailVm(Map<String, dynamic> json) {
    String mapTimestamp(dynamic value) {
      if (value is Timestamp) {
        return value.toDate().toLocal().toString();
      }
      return 'Unknown date';
    }

    final createdAtValue = json['createdAt'];
    final createdAt = createdAtValue is Timestamp ? createdAtValue.toDate().toLocal() : null;

    return AdoptionOfferDetailVm(
      id: json['id'] as String,
      shelterId: json['shelterId'] as String? ?? '',
      dogName: json['dogName'] as String? ?? 'Unnamed dog',
      breedTags: List<String>.from(json['breedTags'] as List? ?? const []),
      ageYears: (json['ageYears'] as num?)?.toInt() ?? 0,
      ageMonths: (json['ageMonths'] as num?)?.toInt() ?? 0,
      size: json['size'] as String? ?? '',
      sex: json['sex'] as String? ?? '',
      city: json['city'] as String? ?? '',
      region: json['region'] as String? ?? '',
      temperamentTags: List<String>.from(json['temperamentTags'] as List? ?? const []),
      photos: List<String>.from(json['photos'] as List? ?? const []),
      status: json['status'] as String? ?? 'hidden',
      createdAt: createdAt,
      createdAtLabel: mapTimestamp(json['createdAt']),
      updatedAtLabel: mapTimestamp(json['updatedAt']),
      description: json['description'] as String?,
      healthNotes: json['healthNotes'] as String?,
    );
  }

  Future<void> updateOfferDetails({
    required String offerId,
    required String dogName,
    required List<String> breedTags,
    required int ageYears,
    required int ageMonths,
    required String size,
    required String sex,
    required String city,
    required String region,
    required List<String> temperamentTags,
    required String status,
    String? description,
    String? healthNotes,
  }) {
    return _remoteDataSource.updateOfferDetails(
      offerId: offerId,
      data: {
        'dogName': dogName,
        'breedTags': breedTags,
        'ageYears': ageYears,
        'ageMonths': ageMonths,
        'size': size,
        'sex': sex,
        'city': city,
        'region': region,
        'temperamentTags': temperamentTags,
        'status': status,
        'description': description?.trim().isEmpty ?? true ? null : description!.trim(),
        'healthNotes': healthNotes?.trim().isEmpty ?? true ? null : healthNotes!.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  Future<void> deleteOffer(String offerId) {
    return _remoteDataSource.deleteOffer(offerId);
  }
}
