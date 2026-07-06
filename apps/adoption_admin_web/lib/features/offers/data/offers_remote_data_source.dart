import 'package:cloud_firestore/cloud_firestore.dart';

class OffersRemoteDataSource {
  OffersRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _offers => _firestore.collection('adoption_offers');

  Future<List<Map<String, dynamic>>> fetchShelterOffers(String shelterId) async {
    final snapshot =
        await _offers.where('shelterId', isEqualTo: shelterId).orderBy('createdAt', descending: true).get();

    return snapshot.docs
        .map((doc) => {
              'id': doc.id,
              ...doc.data(),
            })
        .toList();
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
}
