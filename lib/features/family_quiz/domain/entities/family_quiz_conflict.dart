import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';
import 'package:equatable/equatable.dart';

class FamilyQuizConflict extends Equatable {
  const FamilyQuizConflict({
    required this.code,
    required this.title,
    required this.description,
    required this.severity,
    this.valueCodes = const [],
  });

  final String code;
  final String title;
  final String description;
  final FamilyQuizConflictSeverity severity;
  final List<String> valueCodes;

  @override
  List<Object?> get props => [
    code,
    title,
    description,
    severity,
    valueCodes,
  ];
}
