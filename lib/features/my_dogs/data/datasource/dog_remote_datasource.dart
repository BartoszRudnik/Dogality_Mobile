import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/dog_training/domain/entities/session_completion_result.dart';
import 'package:dogality/features/my_dogs/data/models/dog_profile_model.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_level.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:firebase_storage/firebase_storage.dart';

abstract class DogRemoteDataSource {
  Future<SessionCompletionResult> completeSession({
    required String userId,
    required String dogId,
    required String sessionId,
    required String planCategory,
  });

  Stream<DogProfile> watchDog({
    required String userId,
    required String dogId,
  });

  Stream<List<DogProfile>> watchDogProfiles({
    required String userId,
  });

  Future<DogProfile> saveDogProfile(DogProfile profile);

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
  }) : _firestore = firestore,
       _storage = storage;

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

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
  }) async {
    final ref = _dogDoc(userId: userId, dogId: dogId);

    late SessionCompletionResult result;

    await _firestore.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;

      final data = snap.data()!;

      final completed = List<String>.from(
        (data['completedSessionIds'] as List<dynamic>?) ?? [],
      );
      if (completed.contains(sessionId)) {
        final xp = (data['xp'] as num? ?? 0).toInt();
        result = SessionCompletionResult(
          xpGained: 0,
          newStreak: (data['currentStreak'] as num? ?? 0).toInt(),
          newXp: xp,
          newLevel: DogLevel.fromXp(xp),
          leveledUp: false,
        );
        return;
      }

      final today = _today();
      final yesterday = _yesterday();
      final lastDate = data['lastSessionDate'] as String?;

      var streak = (data['currentStreak'] as num? ?? 0).toInt();
      var longest = (data['longestStreak'] as num? ?? 0).toInt();

      if (lastDate == today) {
      } else if (lastDate == yesterday) {
        streak += 1;
      } else {
        streak = 1;
      }
      if (streak > longest) longest = streak;

      final streakBonus = streak >= 3 ? 5 : 0;
      final xpGain = 10 + streakBonus;
      final oldXp = (data['xp'] as num? ?? 0).toInt();
      final newXp = oldXp + xpGain;

      final oldLevel = DogLevel.fromXp(oldXp);
      final newLevel = DogLevel.fromXp(newXp);

      final scoreKey = _categoryToScoreKey(planCategory);
      int? newScore;

      final currentScores = Map<String, dynamic>.from(
        (data['behaviorScores'] as Map<dynamic, dynamic>?)?.map((k, v) => MapEntry(k.toString(), v)) ?? {},
      );

      final updates = <String, dynamic>{
        'completedSessionIds': FieldValue.arrayUnion([sessionId]),
        'currentStreak': streak,
        'longestStreak': longest,
        'lastSessionDate': today,
        'xp': newXp,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (scoreKey != null) {
        final current = (currentScores[scoreKey] as num? ?? 0).toInt();
        newScore = (current + 8).clamp(0, 100);
        updates['behaviorScores.$scoreKey'] = newScore;
      }

      tx.update(ref, updates);

      result = SessionCompletionResult(
        xpGained: xpGain,
        newStreak: streak,
        newXp: newXp,
        newLevel: newLevel,
        leveledUp: newLevel != oldLevel,
        scoreKey: scoreKey,
        newScore: newScore,
      );
    });

    return result;
  }

  String _today() => _formatDate(DateTime.now());

  String _yesterday() => _formatDate(DateTime.now().subtract(const Duration(days: 1)));

  String _formatDate(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  String? _categoryToScoreKey(String category) => switch (category) {
    'leash' => 'leash',
    'walking' => 'leash',
    'recall' => 'recall',
    'focus' => 'focus',
    'calm' => 'calm',
    'behavior' => 'calm',
    'anxiety' => 'calm',
    'barking' => 'calm',
    'obedience' => 'impulse',
    'confidence' => 'focus',
    _ => null,
  };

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
    return _dogsCollection(userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs.map(DogProfileModel.fromFirestore).toList(),
        );
  }

  @override
  Future<DogProfile> saveDogProfile(DogProfile profile) async {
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
        ? _dogsCollection(profile.userId).doc()
        : _dogDoc(userId: profile.userId, dogId: profile.id);

    await docRef.set(model.toFirestore());

    return DogProfileModel(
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
