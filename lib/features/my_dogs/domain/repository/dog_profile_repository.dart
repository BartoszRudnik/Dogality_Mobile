import 'dart:io';

import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';

abstract class DogProfileRepository {
  Stream<List<DogProfile>> watchDogProfiles(String userId);
  Future<Result<DogProfile, AppFailure>> saveDogProfile(DogProfile profile);
  Future<Result<void, AppFailure>> deleteDogProfile(String userId, String dogId);
  Future<Result<String, AppFailure>> uploadDogPhoto(String userId, String dogId, File photo);
  Future<void> completeSession(String dogId, String sessionId, String userId, String planCategory);
  Stream<DogProfile> watchDog(String dogId, String userId);
}
