import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:equatable/equatable.dart';

class QuizResult extends Equatable {

  const QuizResult({
    required this.date, required this.topMatchBreed, required this.matchPercentage, this.id,
  });
  final int? id;
  final DateTime date;
  final Breed topMatchBreed;
  final int matchPercentage;

  @override
  List<Object?> get props => [id, date, topMatchBreed, matchPercentage];
}
