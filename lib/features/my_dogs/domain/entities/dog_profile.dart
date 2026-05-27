import 'package:equatable/equatable.dart';

class DogProfile extends Equatable {
  const DogProfile({
    required this.id,
    required this.userId,
    required this.breedId,
    required this.breedName,
    required this.name,
    required this.createdAt,
    required this.breedImageEndpointUrl,
    this.completedSessionIds = const [],
    this.photoUrl,
    this.birthDate,
    this.matchPercent,
    this.quizSessionId,
  });

  final String id;
  final String userId;
  final String breedId;
  final String breedName;
  final String name;
  final List<String> completedSessionIds;
  final String breedImageEndpointUrl;
  final String? photoUrl;
  final DateTime? birthDate;
  final int? matchPercent;
  final String? quizSessionId;
  final DateTime createdAt;

  int? get ageInYears {
    if (birthDate == null) return null;
    final now = DateTime.now();
    var age = now.year - birthDate!.year;
    if (now.month < birthDate!.month || (now.month == birthDate!.month && now.day < birthDate!.day)) {
      age--;
    }
    return age;
  }

  @override
  List<Object?> get props => [id, userId, breedId, name, photoUrl, birthDate, completedSessionIds];
}
