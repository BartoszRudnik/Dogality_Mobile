import 'package:dogality/features/dog_training/domain/entities/training_session.dart';
import 'package:equatable/equatable.dart';

class TrainingPlan extends Equatable {
  const TrainingPlan({
    required this.id,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    required this.emoji,
    required this.description,
    required this.targetBreedTags,
    required this.targetBreedSpecsMin,
    required this.targetBreedSpecsMax,
    required this.isFree,
    required this.sessions,
  });

  final String id;
  final String title;
  final String category;
  final String difficulty;
  final int durationMinutes;
  final String emoji;
  final String description;
  final List<String> targetBreedTags;
  final Map<String, int> targetBreedSpecsMin;
  final Map<String, int> targetBreedSpecsMax;
  final bool isFree;
  final List<TrainingSession> sessions;

  @override
  List<Object?> get props => [
    id,
    title,
    category,
    difficulty,
    durationMinutes,
    emoji,
    description,
    targetBreedTags,
    targetBreedSpecsMin,
    targetBreedSpecsMax,
    isFree,
    sessions,
  ];
}
