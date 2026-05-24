import 'package:dogality/features/dog_training/data/models/training_session_model.dart';
import 'package:dogality/features/dog_training/domain/entities/training_plan.dart';

class TrainingPlanModel extends TrainingPlan {
  const TrainingPlanModel({
    required super.id,
    required super.title,
    required super.category,
    required super.difficulty,
    required super.durationMinutes,
    required super.emoji,
    required super.description,
    required super.targetBreedTags,
    required super.targetBreedSpecsMin,
    required super.targetBreedSpecsMax,
    required super.isFree,
    required super.sessions,
  });

  factory TrainingPlanModel.fromJson(Map<String, dynamic> json) {
    return TrainingPlanModel(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String,
      difficulty: json['difficulty'] as String,
      durationMinutes: json['durationMinutes'] as int,
      emoji: json['emoji'] as String,
      description: json['description'] as String,
      targetBreedTags: List<String>.from(json['targetBreedTags'] as List? ?? []),
      targetBreedSpecsMin: Map<String, int>.from(
        (json['targetBreedSpecsMin'] as Map?) ?? const {},
      ),
      targetBreedSpecsMax: Map<String, int>.from(
        (json['targetBreedSpecsMax'] as Map?) ?? const {},
      ),
      isFree: json['isFree'] as bool? ?? false,
      sessions: (json['sessions'] as List? ?? [])
          .map((e) => TrainingSessionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
