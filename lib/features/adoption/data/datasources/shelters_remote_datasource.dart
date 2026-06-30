import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/adoption/data/models/shelter_model.dart';

abstract class SheltersRemoteDataSource {
  Future<ShelterModel> fetchShelter(String shelterId);
  Future<List<ShelterModel>> fetchVerifiedShelters();
}

class SheltersRemoteDataSourceImpl implements SheltersRemoteDataSource {
  SheltersRemoteDataSourceImpl({required FirebaseFirestore firestore}) : _firestore = firestore;

  final FirebaseFirestore _firestore;
  static const _collection = 'shelters';

  @override
  Future<ShelterModel> fetchShelter(String shelterId) async {
    final doc = await _firestore.collection(_collection).doc(shelterId).get();
    if (!doc.exists) throw Exception('Shelter $shelterId not found');
    return ShelterModel.fromFirestore(doc);
  }

  @override
  Future<List<ShelterModel>> fetchVerifiedShelters() async {
    final snapshot = await _firestore.collection(_collection).where('verified', isEqualTo: true).get();
    return snapshot.docs.map(ShelterModel.fromFirestore).toList();
  }
}
