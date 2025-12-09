part of 'quiz_cubit.dart';

enum QuizStatus { initial, inProgress, analyzing, completed }

class QuizState extends Equatable {
  const QuizState({
    this.currentIndex = 0,
    this.userAnswers = const {},
    this.status = QuizStatus.initial,
  });

  factory QuizState.fromMap(Map<String, dynamic> map) {
    return QuizState(
      currentIndex: map['currentIndex'] as int? ?? 0,
      userAnswers:
          (map['userAnswers'] as Map<String, dynamic>?)
              ?.cast<String, Object>() ??
          {},
      status: QuizStatus.values[map['statusIndex'] as int? ?? 0],
    );
  }

  final int currentIndex;
  final Map<String, Object> userAnswers;
  final QuizStatus status;

  bool get isCompleted => status == QuizStatus.completed;
  bool get isAnalyzing => status == QuizStatus.analyzing;

  QuizState copyWith({
    int? currentIndex,
    Map<String, Object>? userAnswers,
    QuizStatus? status,
  }) {
    return QuizState(
      currentIndex: currentIndex ?? this.currentIndex,
      userAnswers: userAnswers ?? this.userAnswers,
      status: status ?? this.status,
    );
  }

  @override
  List<Object> get props => [currentIndex, userAnswers, status];

  Map<String, dynamic> toMap() {
    return {
      'currentIndex': currentIndex,
      'userAnswers': userAnswers,
      'statusIndex': status.index,
    };
  }
}
