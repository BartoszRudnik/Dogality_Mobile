import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/my_dogs/domain/entities/behavior_scores.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';

class DogProfileModel extends DogProfile {
  const DogProfileModel({
    required super.id,
    required super.userId,
    required super.breedId,
    required super.breedName,
    required super.name,
    required super.createdAt,
    required super.breedImageEndpointUrl,
    super.photoUrl,
    super.birthDate,
    super.approximateAge,
    super.matchPercent,
    super.quizSessionId,
    super.completedSessionIds,
    super.currentStreak,
    super.longestStreak,
    super.lastSessionDate,
    super.xp,
    super.behaviorScores,
    super.trainingFocus,
    super.isConsidering,
    super.ownerExperience,
    super.dailyTrainingMinutes,
    super.homeEnvironment,
  });

  factory DogProfileModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;

    BehaviorScores parseScores(dynamic raw) {
      if (raw is! Map) return const BehaviorScores();
      final m = Map<String, dynamic>.from(raw);
      return BehaviorScores(
        leash: (m['leash'] as num? ?? 0).toInt().clamp(0, 100),
        recall: (m['recall'] as num? ?? 0).toInt().clamp(0, 100),
        focus: (m['focus'] as num? ?? 0).toInt().clamp(0, 100),
        calm: (m['calm'] as num? ?? 0).toInt().clamp(0, 100),
        impulse: (m['impulse'] as num? ?? 0).toInt().clamp(0, 100),
      );
    }

    return DogProfileModel(
      id: doc.id,
      userId: data['userId'] as String,
      breedId: data['breedId'] as String,
      breedName: data['breedName'] as String,
      name: data['name'] as String,
      // Older profiles omit this field when no breed image was saved.
      breedImageEndpointUrl: data['breedImageEndpointUrl'] as String? ?? '',
      photoUrl: data['photoUrl'] as String?,
      birthDate: (data['birthDate'] as Timestamp?)?.toDate(),
      approximateAge: data['approximateAge'] as String?,
      matchPercent: data['matchPercent'] as int?,
      quizSessionId: data['quizSessionId'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      completedSessionIds: List<String>.from(
        (data['completedSessionIds'] as List<dynamic>?) ?? const [],
      ),
      currentStreak: (data['currentStreak'] as num? ?? 0).toInt(),
      longestStreak: (data['longestStreak'] as num? ?? 0).toInt(),
      lastSessionDate: data['lastSessionDate'] as String?,
      xp: (data['xp'] as num? ?? 0).toInt(),
      behaviorScores: parseScores(data['behaviorScores']),
      trainingFocus: data['trainingFocus'] as String?,
      isConsidering: data['isConsidering'] as bool? ?? false,
      ownerExperience: data['ownerExperience'] as String?,
      dailyTrainingMinutes: (data['dailyTrainingMinutes'] as num?)?.toInt(),
      homeEnvironment: data['homeEnvironment'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId,
    'breedId': breedId,
    'breedName': breedName,
    'name': name,
    'completedSessionIds': completedSessionIds,
    'breedImageEndpointUrl': breedImageEndpointUrl,
    if (photoUrl != null) 'photoUrl': photoUrl,
    'birthDate': birthDate == null ? null : Timestamp.fromDate(birthDate!),
    'approximateAge': approximateAge,
    if (matchPercent != null) 'matchPercent': matchPercent,
    if (quizSessionId != null) 'quizSessionId': quizSessionId,
    'createdAt': Timestamp.fromDate(createdAt),
    'currentStreak': currentStreak,
    'longestStreak': longestStreak,
    if (lastSessionDate != null) 'lastSessionDate': lastSessionDate,
    'xp': xp,
    'behaviorScores': {
      'leash': behaviorScores.leash,
      'recall': behaviorScores.recall,
      'focus': behaviorScores.focus,
      'calm': behaviorScores.calm,
      'impulse': behaviorScores.impulse,
    },
    if (trainingFocus != null) 'trainingFocus': trainingFocus,
    'isConsidering': isConsidering,
    if (ownerExperience != null) 'ownerExperience': ownerExperience,
    if (dailyTrainingMinutes != null)
      'dailyTrainingMinutes': dailyTrainingMinutes,
    if (homeEnvironment != null) 'homeEnvironment': homeEnvironment,
  };
}
