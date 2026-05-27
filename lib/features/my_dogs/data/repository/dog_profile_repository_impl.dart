import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/my_dogs/data/datasource/dog_remote_datasource.dart';
import 'package:dogality/features/my_dogs/data/models/dog_profile_model.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/domain/repository/dog_profile_repository.dart';
import 'package:firebase_storage/firebase_storage.dart';

class DogProfileRepositoryImpl implements DogProfileRepository {
  const DogProfileRepositoryImpl({
    required FirebaseFirestore firestore,
    required FirebaseStorage storage,
    required DogRemoteDataSource dogRemoteDataSource,
  }) : _dogRemoteDataSource = dogRemoteDataSource,
       _storage = storage,
       _firestore = firestore;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final DogRemoteDataSource _dogRemoteDataSource;

  CollectionReference _col(String userId) => _firestore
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
  Future<void> completeSession(
    String dogId,
    String sessionId,
    String userId,
  ) {
    return _dogRemoteDataSource.completeSession(
      dogId: dogId,
      sessionId: sessionId,
      userId: userId,
    );
  }

  @override
  Stream<DogProfile> watchDog(
    String dogId,
    String userId,
  ) => _dogRemoteDataSource.watchDog(
    dogId: dogId,
    userId: userId,
  );

  @override
  Stream<List<DogProfile>> watchDogProfiles(String userId) {
    return _col(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map(DogProfileModel.fromFirestore).toList(),
        );
  }

  @override
  Future<Result<DogProfile, AppFailure>> saveDogProfile(DogProfile profile) async {
    try {
      final model = DogProfileModel(
        id: profile.id,
        userId: profile.userId,
        breedId: profile.breedId,
        breedName: profile.breedName,
        name: profile.name,
        photoUrl: profile.photoUrl,
        birthDate: profile.birthDate,
        matchPercent: profile.matchPercent,
        quizSessionId: profile.quizSessionId,
        createdAt: profile.createdAt,
        breedImageEndpointUrl: profile.breedImageEndpointUrl,
        completedSessionIds: profile.completedSessionIds,
      );

      final docRef = profile.id.isEmpty
          ? _col(
              profile.userId,
            ).doc()
          : _col(
              profile.userId,
            ).doc(
              profile.id,
            );

      await docRef.set(
        model.toFirestore(),
      );

      return Success(
        DogProfileModel(
          id: docRef.id,
          userId: profile.userId,
          breedId: profile.breedId,
          breedName: profile.breedName,
          name: profile.name,
          photoUrl: profile.photoUrl,
          birthDate: profile.birthDate,
          matchPercent: profile.matchPercent,
          quizSessionId: profile.quizSessionId,
          createdAt: profile.createdAt,
          breedImageEndpointUrl: profile.breedImageEndpointUrl,
          completedSessionIds: profile.completedSessionIds,
        ),
      );
    } on Exception catch (e) {
      return Failure(
        ServerFailure(
          e.toString(),
        ),
      );
    }
  }

  @override
  Future<Result<void, AppFailure>> deleteDogProfile(String userId, String dogId) async {
    try {
      await _col(
            userId,
          )
          .doc(
            dogId,
          )
          .delete();

      try {
        await _storage
            .ref(
              'users/$userId/dogs/$dogId',
            )
            .delete();
      } on Exception catch (_) {}
      return const Success(null);
    } on Exception catch (e) {
      return Failure(
        ServerFailure(
          e.toString(),
        ),
      );
    }
  }

  @override
  Future<Result<String, AppFailure>> uploadDogPhoto(
    String userId,
    String dogId,
    File photo,
  ) async {
    try {
      final path = 'users/$userId/dogs/$dogId/profile.jpg';
      final ref = _storage.ref(path);

      await ref.putFile(
        photo,
        SettableMetadata(
          contentType: 'image/jpeg',
        ),
      );

      final url = await ref.getDownloadURL();

      await _col(userId).doc(dogId).update({
        'photoUrl': url,
        'photoPath': path,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return Success(url);
    } on Exception catch (e) {
      return Failure(
        ServerFailure(e.toString()),
      );
    }
  }
}
