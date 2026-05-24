import 'package:equatable/equatable.dart';

class TrainingSession extends Equatable {
  const TrainingSession({
    required this.id,
    required this.day,
    required this.title,
    required this.tip,
    required this.steps,
  });

  final String id;
  final int day;
  final String title;
  final String tip;
  final List<String> steps;

  @override
  List<Object?> get props => [id, day, title, tip, steps];
}
