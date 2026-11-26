import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:dogality/features/dog_training/domain/entities/session_completion_result.dart';
import 'package:dogality/features/my_dogs/data/models/dog_profile_model.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_level.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_storage/firebase_storage.dart';

abstract class DogRemoteDataSource {
  Future<SessionCompletionResult> completeSession({
    required String userId,
    required String dogId,
    required String sessionId,
    required String planCategory,
    required String planId,
  });

  Stream<DogProfile> watchDog({
    required String userId,
    required String dogId,
  });

  Stream<List<DogProfile>> watchDogProfiles({
    required String userId,
  });

  Future<DogProfile> saveDogProfile(
    DogProfile profile, {
    required String requestId,
  });

  Future<void> deleteDogProfile({
    required String userId,
    required String dogId,
  });

  Future<String> uploadDogPhoto({
    required String userId,
    required String dogId,
    required File photo,
  });
}

class DogRemoteDataSourceImpl implements DogRemoteDataSource {
  const DogRemoteDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseStorage storage,
    required FirebaseFunctions functions,
    required FirebaseAuth auth,
    required FirebaseAppCheck appCheck,
    required FirebaseCrashlytics crashlytics,
  }) : _firestore = firestore,
       _storage = storage,
       _functions = functions,
       _auth = auth,
       _appCheck = appCheck,
       _crashlytics = crashlytics;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final FirebaseFunctions _functions;
  final FirebaseAuth _auth;
  final FirebaseAppCheck _appCheck;
  final FirebaseCrashlytics _crashlytics;

  CollectionReference<Map<String, dynamic>> _dogsCollection(String userId) =>
      _firestore.collection('users').doc(userId).collection('dogs');

  DocumentReference<Map<String, dynamic>> _dogDoc({
    required String userId,
    required String dogId,
  }) => _dogsCollection(userId).doc(dogId);

  Reference _dogPhotoRef({
    required String userId,
    required String dogId,
  }) => _storage.ref('users/$userId/dogs/$dogId/profile.jpg');

  @override
  Future<SessionCompletionResult> completeSession({
    required String userId,
    required String dogId,
    required String sessionId,
    required String planCategory,
    required String planId,
  }) async {
    final response = await _functions
        .httpsCallable('completeDogTrainingSession')
        .call<Map<String, dynamic>>({
          'dogId': dogId,
          'sessionId': sessionId,
          'planCategory': planCategory,
          'planId': planId,
        });
    final data = response.data;
    final newXp = (data['newXp'] as num).toInt();
    return SessionCompletionResult(
      xpGained: (data['xpGained'] as num).toInt(),
      newStreak: (data['newStreak'] as num).toInt(),
      newXp: newXp,
      newLevel: DogLevel.fromXp(newXp),
      leveledUp: data['leveledUp'] as bool? ?? false,
      scoreKey: data['scoreKey'] as String?,
      newScore: (data['newScore'] as num?)?.toInt(),
    );
  }

  @override
  Stream<DogProfile> watchDog({
    required String userId,
    required String dogId,
  }) {
    return _dogDoc(
      userId: userId,
      dogId: dogId,
    ).snapshots().map(DogProfileModel.fromFirestore);
  }

  @override
  Stream<List<DogProfile>> watchDogProfiles({
    required String userId,
  }) {
    return _watchProfileSnapshots(userId)
        .map(
          (snap) => snap.docs.map(DogProfileModel.fromFirestore).toList(),
        )
        .handleError((Object error, StackTrace stack) {
          _reportProfileReadError(error, stack, reason: 'My Dogs profile read');
          Error.throwWithStackTrace(error, stack);
        });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _watchProfileSnapshots(
    String userId,
  ) async* {
    final query = _dogsCollection(
      userId,
    ).orderBy('createdAt', descending: true);
    try {
      await for (final snapshot in query.snapshots()) {
        yield snapshot;
      }
    } on FirebaseException catch (error) {
      if (error.code != 'permission-denied' &&
          error.code != 'unauthenticated') {
        rethrow;
      }
      if (!await _refreshProfileReadCredentials(userId)) rethrow;
      // A rejected Firestore listener is terminal. Subscribe once with fresh
      // credentials, keeping any initial cached snapshot visible during retry.
      yield* query.snapshots();
    }
  }

  Future<bool> _refreshProfileReadCredentials(String userId) async {
    final user = _auth.currentUser;
    if (user == null || user.uid != userId) return false;
    const timeout = Duration(seconds: 8);
    var reason = 'My Dogs App Check refresh';
    try {
      final appCheckToken = await _appCheck.getToken(true).timeout(timeout);
      if (appCheckToken == null || appCheckToken.isEmpty) {
        throw StateError('Missing App Check token');
      }
      if (_auth.currentUser?.uid != userId) return false;
      reason = 'My Dogs Firebase Auth refresh';
      final authToken = await user.getIdToken(true).timeout(timeout);
      if (authToken == null || authToken.isEmpty) {
        throw StateError('Missing Firebase Auth token');
      }
      return _auth.currentUser?.uid == userId;
    } on Object catch (error, stack) {
      _reportProfileReadError(error, stack, reason: reason);
      return false;
    }
  }

  void _reportProfileReadError(
    Object error,
    StackTrace stack, {
    required String reason,
  }) {
    // Raw exceptions may carry document paths, identifiers or field values.
    final code =
        error is FirebaseException &&
            RegExp(r'^[a-z][a-z0-9-]{0,63}$').hasMatch(error.code)
        ? error.code
        : error.runtimeType.toString();
    _crashlytics.recordError(code, stack, reason: reason).ignore();
  }

  @override
  Future<DogProfile> saveDogProfile(
    DogProfile profile, {
    required String requestId,
  }) async {
    final response = await _functions
        .httpsCallable('saveMyDogProfile')
        .call<Map<String, dynamic>>({
          'requestId': requestId,
          if (profile.id.isNotEmpty) 'dogId': profile.id,
          'profile': {
            'breedId': profile.breedId,
            'breedName': profile.breedName,
            'name': profile.name,
            'breedImageEndpointUrl': profile.breedImageEndpointUrl,
            'birthDateMs': profile.birthDate?.millisecondsSinceEpoch,
            'approximateAge': profile.approximateAge,
            'matchPercent': profile.matchPercent,
            'quizSessionId': profile.quizSessionId,
            'trainingFocus': profile.trainingFocus,
            'isConsidering': profile.isConsidering,
            'ownerExperience': profile.ownerExperience,
            'dailyTrainingMinutes': profile.dailyTrainingMinutes,
            'homeEnvironment': profile.homeEnvironment,
          },
        });
    final data = response.data;
    final dogId = data['dogId'] as String;
    final createdAtMs = (data['createdAtMs'] as num).toInt();

    return DogProfileModel(
      id: dogId,
      userId: profile.userId,
      breedId: profile.breedId,
      breedName: profile.breedName,
      name: profile.name,
      photoUrl: profile.photoUrl,
      birthDate: profile.birthDate,
      approximateAge: profile.approximateAge,
      matchPercent: profile.matchPercent,
      quizSessionId: profile.quizSessionId,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
      breedImageEndpointUrl: profile.breedImageEndpointUrl,
      completedSessionIds: profile.completedSessionIds,
      currentStreak: profile.currentStreak,
      longestStreak: profile.longestStreak,
      lastSessionDate: profile.lastSessionDate,
      xp: profile.xp,
      behaviorScores: profile.behaviorScores,
      trainingFocus: profile.trainingFocus,
      isConsidering: profile.isConsidering,
      ownerExperience: profile.ownerExperience,
      dailyTrainingMinutes: profile.dailyTrainingMinutes,
      homeEnvironment: profile.homeEnvironment,
    );
  }

  @override
  Future<void> deleteDogProfile({
    required String userId,
    required String dogId,
  }) async {
    await _dogDoc(userId: userId, dogId: dogId).delete();

    try {
      await _dogPhotoRef(userId: userId, dogId: dogId).delete();
    } on Exception catch (_) {}
  }

  @override
  Future<String> uploadDogPhoto({
    required String userId,
    required String dogId,
    required File photo,
  }) async {
    final ref = _dogPhotoRef(userId: userId, dogId: dogId);

    await ref.putFile(
      photo,
      SettableMetadata(
        contentType: 'image/jpeg',
      ),
    );

    final url = await ref.getDownloadURL();

    await _dogDoc(userId: userId, dogId: dogId).update({
      'photoUrl': url,
      'photoPath': ref.fullPath,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return url;
  }
}
