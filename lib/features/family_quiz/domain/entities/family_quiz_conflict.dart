import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:equatable/equatable.dart';

class FamilyQuizConflict extends Equatable {
  const FamilyQuizConflict({
    required this.code,
    required this.title,
    required this.description,
    required this.severity,
  });

  final String code;
  final String title;
  final String description;
  final FamilyQuizConflictSeverity severity;

  @override
  List<Object?> get props => [
    code,
    title,
    description,
    severity,
  ];
}
