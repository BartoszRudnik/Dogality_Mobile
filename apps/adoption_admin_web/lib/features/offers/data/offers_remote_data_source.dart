import 'package:cloud_firestore/cloud_firestore.dart';

class OffersRemoteDataSource {
  OffersRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _offers => _firestore.collection('adoption_offers');

  Future<List<Map<String, dynamic>>> fetchShelterOffers(String shelterId) async {
    final snapshot =
        await _offers.where('shelterId', isEqualTo: shelterId).orderBy('createdAt', descending: true).get();

    return snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  Future<Map<String, dynamic>> fetchOfferById(String offerId) async {
    final doc = await _offers.doc(offerId).get();

    if (!doc.exists || doc.data() == null) {
      throw Exception('Offer not found');
    }

    return {'id': doc.id, ...doc.data()!};
  }

  Future<void> createOffer(Map<String, dynamic> data) async {
    await _offers.add(data);
  }

  Future<void> updateOfferStatus({
    required String offerId,
    required String status,
  }) async {
    await _offers.doc(offerId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateOfferPhotos({
    required String offerId,
    required List<String> photos,
  }) async {
    await _offers.doc(offerId).update({
      'photos': photos,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateOfferDetails({
    required String offerId,
    required Map<String, dynamic> data,
  }) async {
    await _offers.doc(offerId).update(data);
  }

  Future<void> deleteOffer(String offerId) async {
    await _offers.doc(offerId).delete();
  }
}
