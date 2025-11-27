part of 'quiz_cubit.dart';

class QuizState extends Equatable {
  final int currentIndex;
  final Map<String, Object> userAnswers;
  final bool isCompleted;

  const QuizState({
    this.currentIndex = 0,
    this.userAnswers = const {},
    this.isCompleted = false,
  });

  QuizState copyWith({
    int? currentIndex,
    Map<String, Object>? userAnswers,
    bool? isCompleted,
  }) {
    return QuizState(
      currentIndex: currentIndex ?? this.currentIndex,
      userAnswers: userAnswers ?? this.userAnswers,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object> get props => [currentIndex, userAnswers, isCompleted];

  Map<String, dynamic> toMap() {
    return {
      'currentIndex': currentIndex,
      'userAnswers': userAnswers,
      'isCompleted': isCompleted,
    };
  }

  factory QuizState.fromMap(Map<String, dynamic> map) {
    return QuizState(
      currentIndex: map['currentIndex'] as int? ?? 0,
      userAnswers:
          (map['userAnswers'] as Map<String, dynamic>?)
              ?.cast<String, Object>() ??
          {},
      isCompleted: map['isCompleted'] as bool? ?? false,
    );
  }
}
