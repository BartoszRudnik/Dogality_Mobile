import 'dart:io';

import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/adoption/domain/repositories/adoption_repository.dart';

class UploadAdoptionPhoto {
  const UploadAdoptionPhoto(this._repository);

  final AdoptionRepository _repository;

  Future<Result<String, AppFailure>> call(UploadAdoptionPhotoParams params) =>
      _repository.uploadPhoto(params.shelterId, params.offerId, params.file);
}

class UploadAdoptionPhotoParams {
  const UploadAdoptionPhotoParams({
    required this.shelterId,
    required this.offerId,
    required this.file,
  });

  final String shelterId;
  final String offerId;
  final File file;
}
