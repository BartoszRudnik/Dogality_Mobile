import 'package:dogality/features/my_dogs/domain/entities/behavior_scores.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_level.dart';
import 'package:equatable/equatable.dart';

class DogProfile extends Equatable {
  const DogProfile({
    required this.id,
    required this.userId,
    required this.breedId,
    required this.breedName,
    required this.name,
    required this.createdAt,
    required this.breedImageEndpointUrl,
    this.completedSessionIds = const [],
    this.photoUrl,
    this.birthDate,
    this.approximateAge,
    this.matchPercent,
    this.quizSessionId,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastSessionDate,
    this.xp = 0,
    this.behaviorScores = const BehaviorScores(),
    this.trainingFocus,
    this.isConsidering = false,
    this.ownerExperience,
    this.dailyTrainingMinutes,
    this.homeEnvironment,
  });

  final String id;
  final String userId;
  final String breedId;
  final String breedName;
  final String name;
  final List<String> completedSessionIds;
  final String breedImageEndpointUrl;
  final String? photoUrl;
  final DateTime? birthDate;
  final String? approximateAge;
  final int? matchPercent;
  final String? quizSessionId;
  final DateTime createdAt;
  final int currentStreak;
  final int longestStreak;
  final String? lastSessionDate;
  final int xp;
  final BehaviorScores behaviorScores;
  final String? trainingFocus;
  final bool isConsidering;
  final String? ownerExperience;
  final int? dailyTrainingMinutes;
  final String? homeEnvironment;

  int get sessionsCompleted => completedSessionIds.length;

  DogLevel get level => DogLevel.fromXp(xp);

  double get levelProgress {
    final current = level;
    final next = current.next;
    if (next == null) return 1;
    final prevThreshold = current == DogLevel.pup ? 0 : current.xpThreshold;
    final range = next.xpThreshold - prevThreshold;
    final progress = xp - prevThreshold;
    return (progress / range).clamp(0.0, 1.0);
  }

  int? get ageInYears {
    if (birthDate == null) return null;
    final now = DateTime.now();
    var age = now.year - birthDate!.year;
    if (now.month < birthDate!.month ||
        (now.month == birthDate!.month && now.day < birthDate!.day)) {
      age--;
    }
    return age;
  }

  DogProfile copyWith({
    String? breedId,
    String? breedName,
    String? name,
    String? photoUrl,
    DateTime? birthDate,
    String? approximateAge,
    int? currentStreak,
    int? longestStreak,
    String? lastSessionDate,
    int? xp,
    BehaviorScores? behaviorScores,
    List<String>? completedSessionIds,
    String? trainingFocus,
    bool? isConsidering,
    String? ownerExperience,
    int? dailyTrainingMinutes,
    String? homeEnvironment,
  }) => DogProfile(
    id: id,
    userId: userId,
    breedId: breedId ?? this.breedId,
    breedName: breedName ?? this.breedName,
    name: name ?? this.name,
    createdAt: createdAt,
    breedImageEndpointUrl: breedImageEndpointUrl,
    photoUrl: photoUrl ?? this.photoUrl,
    birthDate: birthDate ?? this.birthDate,
    approximateAge: approximateAge ?? this.approximateAge,
    matchPercent: matchPercent,
    quizSessionId: quizSessionId,
    completedSessionIds: completedSessionIds ?? this.completedSessionIds,
    currentStreak: currentStreak ?? this.currentStreak,
    longestStreak: longestStreak ?? this.longestStreak,
    lastSessionDate: lastSessionDate ?? this.lastSessionDate,
    xp: xp ?? this.xp,
    behaviorScores: behaviorScores ?? this.behaviorScores,
    trainingFocus: trainingFocus ?? this.trainingFocus,
    isConsidering: isConsidering ?? this.isConsidering,
    ownerExperience: ownerExperience ?? this.ownerExperience,
    dailyTrainingMinutes: dailyTrainingMinutes ?? this.dailyTrainingMinutes,
    homeEnvironment: homeEnvironment ?? this.homeEnvironment,
  );

  @override
  List<Object?> get props => [
    id,
    userId,
    breedId,
    name,
    photoUrl,
    birthDate,
    approximateAge,
    completedSessionIds,
    currentStreak,
    longestStreak,
    xp,
    behaviorScores,
    trainingFocus,
    isConsidering,
    ownerExperience,
    dailyTrainingMinutes,
    homeEnvironment,
  ];
}
