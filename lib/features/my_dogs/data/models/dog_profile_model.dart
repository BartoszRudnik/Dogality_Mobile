import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';

class DogProfileModel extends DogProfile {
  const DogProfileModel({
    required super.id,
    required super.userId,
    required super.breedId,
    required super.breedName,
    required super.name,
    required super.createdAt,
    super.photoUrl,
    super.birthDate,
    super.matchPercent,
    super.quizSessionId,
    super.breedImageEndpointUrl,
    super.completedSessionIds,
  });

  factory DogProfileModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;

    return DogProfileModel(
      id: doc.id,
      userId: data['userId'] as String,
      breedId: data['breedId'] as String,
      breedName: data['breedName'] as String,
      name: data['name'] as String,
      breedImageEndpointUrl: data['breedImageEndpointUrl'] as String?,
      photoUrl: data['photoUrl'] as String?,
      birthDate: (data['birthDate'] as Timestamp?)?.toDate(),
      matchPercent: data['matchPercent'] as int?,
      quizSessionId: data['quizSessionId'] as String?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      completedSessionIds: List<String>.from(
        (data['completedSessionIds'] as List<dynamic>?) ?? const [],
      ),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId,
    'breedId': breedId,
    'breedName': breedName,
    'name': name,
    'completedSessionIds': completedSessionIds,
    if (breedImageEndpointUrl != null) 'breedImageEndpointUrl': breedImageEndpointUrl,
    if (photoUrl != null) 'photoUrl': photoUrl,
    if (birthDate != null) 'birthDate': Timestamp.fromDate(birthDate!),
    if (matchPercent != null) 'matchPercent': matchPercent,
    if (quizSessionId != null) 'quizSessionId': quizSessionId,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}
