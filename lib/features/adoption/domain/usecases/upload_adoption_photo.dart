import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/adoption_repository.dart';

class UploadAdoptionPhoto
    implements UseCase<String, UploadAdoptionPhotoParams> {
  const UploadAdoptionPhoto(this._repository);

  final AdoptionRepository _repository;

  @override
  Future<Either<Failure, String>> call(UploadAdoptionPhotoParams params) =>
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
