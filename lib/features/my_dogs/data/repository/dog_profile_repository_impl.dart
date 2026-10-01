import 'dart:io';

import 'package:cloud_functions/cloud_functions.dart' hide Result;
import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/dog_training/domain/entities/session_completion_result.dart';
import 'package:dogality/features/my_dogs/data/datasource/dog_remote_datasource.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/domain/repository/dog_profile_repository.dart';

class DogProfileRepositoryImpl implements DogProfileRepository {
  const DogProfileRepositoryImpl({
    required DogRemoteDataSource dogRemoteDataSource,
  }) : _dogRemoteDataSource = dogRemoteDataSource;

  final DogRemoteDataSource _dogRemoteDataSource;

  @override
  Future<SessionCompletionResult> completeSession(
    String dogId,
    String sessionId,
    String userId,
    String planCategory,
    String planId,
  ) {
    return _dogRemoteDataSource.completeSession(
      userId: userId,
      dogId: dogId,
      sessionId: sessionId,
      planCategory: planCategory,
      planId: planId,
    );
  }

  @override
  Stream<DogProfile> watchDog(
    String dogId,
    String userId,
  ) {
    return _dogRemoteDataSource.watchDog(
      userId: userId,
      dogId: dogId,
    );
  }

  @override
  Stream<List<DogProfile>> watchDogProfiles(String userId) {
    return _dogRemoteDataSource.watchDogProfiles(
      userId: userId,
    );
  }

  @override
  Future<Result<DogProfile, AppFailure>> saveDogProfile(
    DogProfile profile, {
    required String requestId,
  }) async {
    try {
      final savedProfile = await _dogRemoteDataSource.saveDogProfile(
        profile,
        requestId: requestId,
      );
      return Success(savedProfile);
    } on FirebaseFunctionsException catch (e) {
      final details = e.details;
      if (e.code == 'failed-precondition' &&
          details is Map &&
          details['reason'] == 'premium_required') {
        return const Failure(QuotaFailure());
      }
      return Failure(ServerFailure(e.message ?? e.code));
    } on Exception catch (e) {
      return Failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void, AppFailure>> deleteDogProfile(
    String userId,
    String dogId,
  ) async {
    try {
      await _dogRemoteDataSource.deleteDogProfile(
        userId: userId,
        dogId: dogId,
      );
      return const Success(null);
    } on Exception catch (e) {
      return Failure(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<String, AppFailure>> uploadDogPhoto(
    String userId,
    String dogId,
    File photo,
  ) async {
    try {
      final url = await _dogRemoteDataSource.uploadDogPhoto(
        userId: userId,
        dogId: dogId,
        photo: photo,
      );
      return Success(url);
    } on Exception catch (e) {
      return Failure(ServerFailure(e.toString()));
    }
  }
}
