import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class PhotoUploadRemoteDataSource {
  PhotoUploadRemoteDataSource(
    this._storage,
    this._firestore,
  );

  final FirebaseStorage _storage;
  final FirebaseFirestore _firestore;

  Future<String> uploadPhoto({
    required String shelterId,
    required String offerId,
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
  }) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final safeName = fileName.replaceAll(' ', '_');
    final ref = _storage.ref(
      'adoption_photos/$shelterId/$offerId/${timestamp}_$safeName',
    );

    final metadata = SettableMetadata(contentType: mimeType);

    final task = await ref.putData(bytes, metadata);
    return task.ref.getDownloadURL();
  }

  Future<void> appendPhotosToOffer({
    required String offerId,
    required List<String> photoUrls,
  }) async {
    await _firestore.collection('adoption_offers').doc(offerId).update({
      'photos': FieldValue.arrayUnion(photoUrls),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> replacePhotos({
    required String offerId,
    required List<String> photoUrls,
  }) async {
    await _firestore.collection('adoption_offers').doc(offerId).update({
      'photos': photoUrls,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deletePhotoByUrl(String photoUrl) async {
    final ref = _storage.refFromURL(photoUrl);
    await ref.delete();
  }
}
