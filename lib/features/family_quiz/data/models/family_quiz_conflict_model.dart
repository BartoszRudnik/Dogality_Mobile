import 'package:dogality/features/family_quiz/domain/entities/family_quiz_conflict.dart';
import 'package:dogality/features/family_quiz/domain/entities/family_quiz_enums.dart';

class FamilyQuizConflictModel extends FamilyQuizConflict {
  const FamilyQuizConflictModel({
    required super.code,
    required super.title,
    required super.description,
    required super.severity,
    super.valueCodes,
  });

  factory FamilyQuizConflictModel.fromMap(Map<String, dynamic> map) {
    return FamilyQuizConflictModel(
      code: map['code'] as String? ?? '',
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      severity: _severityFromString(map['severity'] as String?),
      valueCodes: (map['valueCodes'] as List<dynamic>? ?? const [])
          .whereType<String>()
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'title': title,
      'description': description,
      'severity': _severityToString(severity),
      'valueCodes': valueCodes,
    };
  }

  static FamilyQuizConflictSeverity _severityFromString(String? value) {
    switch (value) {
      case 'medium':
        return FamilyQuizConflictSeverity.medium;
      case 'high':
        return FamilyQuizConflictSeverity.high;
      case 'low':
      default:
        return FamilyQuizConflictSeverity.low;
    }
  }

  static String _severityToString(FamilyQuizConflictSeverity severity) {
    switch (severity) {
      case FamilyQuizConflictSeverity.low:
        return 'low';
      case FamilyQuizConflictSeverity.medium:
        return 'medium';
      case FamilyQuizConflictSeverity.high:
        return 'high';
    }
  }
}
