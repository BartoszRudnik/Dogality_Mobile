import 'package:dogality/features/dog_training/domain/entities/training_session.dart';

class TrainingSessionModel extends TrainingSession {
  const TrainingSessionModel({
    required super.id,
    required super.day,
    required super.title,
    required super.tip,
    required super.steps,
  });

  factory TrainingSessionModel.fromJson(Map<String, dynamic> json) {
    return TrainingSessionModel(
      id: json['id'] as String,
      day: json['day'] as int,
      title: json['title'] as String,
      tip: json['tip'] as String? ?? '',
      steps: List<String>.from(json['steps'] as List),
    );
  }
}
