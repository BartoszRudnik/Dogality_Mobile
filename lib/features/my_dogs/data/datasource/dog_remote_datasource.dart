import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/my_dogs/data/models/dog_profile_model.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';

abstract class DogRemoteDataSource {
  Future<void> completeSession({
    required String dogId,
    required String sessionId,
    required String userId,
  });

  Stream<DogProfile> watchDog({
    required String dogId,
    required String userId,
  });
}

class DogRemoteDataSourceImpl implements DogRemoteDataSource {
  const DogRemoteDataSourceImpl({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _dogs(String userId) => _firestore
      .collection(
        'users',
      )
      .doc(
        userId,
      )
      .collection(
        'dogs',
      );

  @override
  Future<void> completeSession({
    required String dogId,
    required String sessionId,
    required String userId,
  }) {
    return _dogs(userId).doc(dogId).update({
      'completedSessionIds': FieldValue.arrayUnion([sessionId]),
    });
  }

  @override
  Stream<DogProfile> watchDog({
    required String dogId,
    required String userId,
  }) {
    return _dogs(userId)
        .doc(dogId)
        .snapshots()
        .map(
          DogProfileModel.fromFirestore,
        );
  }
}
