import 'package:dogality/features/my_dogs/domain/entities/dog_level.dart';

class SessionCompletionResult {
  const SessionCompletionResult({
    required this.xpGained,
    required this.newStreak,
    required this.newXp,
    required this.newLevel,
    required this.leveledUp,
    this.scoreKey,
    this.newScore,
  });

  final int xpGained;
  final int newStreak;
  final int newXp;
  final DogLevel newLevel;
  final bool leveledUp;
  final String? scoreKey;
  final int? newScore;
}
