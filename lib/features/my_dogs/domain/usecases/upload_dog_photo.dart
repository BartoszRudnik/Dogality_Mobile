import 'dart:io';

import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/my_dogs/domain/repository/dog_profile_repository.dart';

class UploadDogPhoto {
  const UploadDogPhoto({
    required this.repository,
  });

  final DogProfileRepository repository;

  Future<Result<String, AppFailure>> call(
    String userId,
    String dogId,
    File photo,
  ) => repository.uploadDogPhoto(userId, dogId, photo);
}
