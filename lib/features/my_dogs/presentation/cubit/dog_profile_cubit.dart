import 'dart:async';
import 'dart:io';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/domain/usecases/delete_dog_profie.dart';
import 'package:dogality/features/my_dogs/domain/usecases/save_dog_profile.dart';
import 'package:dogality/features/my_dogs/domain/usecases/upload_dog_photo.dart';
import 'package:dogality/features/my_dogs/domain/usecases/watch_dog_profiles.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'dog_profile_state.dart';

class DogProfileCubit extends Cubit<DogProfileState> {
  DogProfileCubit({
    required WatchDogProfiles watchDogProfiles,
    required SaveDogProfile saveDogProfile,
    required DeleteDogProfile deleteDogProfile,
    required UploadDogPhoto uploadDogPhoto,
    required BreedsRepository breedsRepository,
    required AnalyticsService analyticsService,
  }) : _analyticsService = analyticsService,
       _breedsRepository = breedsRepository,
       _watchDogProfiles = watchDogProfiles,
       _saveDogProfile = saveDogProfile,
       _deleteDogProfile = deleteDogProfile,
       _uploadDogPhoto = uploadDogPhoto,
       super(DogProfileInitial());

  final WatchDogProfiles _watchDogProfiles;
  final SaveDogProfile _saveDogProfile;
  final DeleteDogProfile _deleteDogProfile;
  final UploadDogPhoto _uploadDogPhoto;
  final BreedsRepository _breedsRepository;
  final AnalyticsService _analyticsService;

  StreamSubscription<List<DogProfile>>? _subscription;

  Future<void> watchProfiles(String userId) async {
    emit(DogProfileLoading());

    await _subscription?.cancel();

    _subscription = _watchDogProfiles(userId).listen(
      (dogs) => emit(
        DogProfileLoaded(
          dogs: dogs,
        ),
      ),
      onError: (Object e, _) => emit(
        DogProfileError(
          message: e.toString(),
        ),
      ),
    );
  }

  Future<bool> saveDog({
    required String userId,
    required String breedId,
    required String breedName,
    required String name,
    DateTime? birthDate,
    int? matchPercent,
    String? quizSessionId,
    File? photo,
  }) async {
    final currentDogs = state is DogProfileLoaded ? (state as DogProfileLoaded).dogs : <DogProfile>[];

    emit(
      DogProfileSaving(
        dogs: currentDogs,
      ),
    );

    final breedData = await _breedsRepository.getBreedById(breedId);

    final profile = DogProfile(
      id: '',
      userId: userId,
      breedId: breedId,
      breedName: breedName,
      name: name,
      breedImageEndpointUrl: breedData!.imageUrlEndpoint,
      birthDate: birthDate,
      matchPercent: matchPercent,
      quizSessionId: quizSessionId,
      createdAt: DateTime.now(),
    );

    final result = await _saveDogProfile(profile);

    switch (result) {
      case Success(value: final dogProfile):
        if (photo != null) {
          final uploadResult = await _uploadDogPhoto(
            userId,
            dogProfile.id,
            photo,
          );

          switch (uploadResult) {
            case Success(value: _):
              try {
                await _analyticsService.logDogPhotoUploaded(
                  dogId: dogProfile.id,
                  source: 'profile_creation',
                );
              } on Exception catch (_) {}
            case Failure(error: _):
          }
        }

        return true;
      case Failure(error: final failure):
        emit(
          DogProfileError(
            message: failure.message,
          ),
        );
        return false;
    }
  }

  Future<bool> deleteDog(String userId, String dogId) async {
    final currentDogs = state is DogProfileLoaded ? (state as DogProfileLoaded).dogs : <DogProfile>[];

    emit(
      DogProfileDeleting(
        dogs: currentDogs,
        deletingDogId: dogId,
      ),
    );

    final result = await _deleteDogProfile(userId, dogId);

    switch (result) {
      case Success(value: _):
        return true;
      case Failure(error: final failure):
        emit(
          DogProfileError(
            message: failure.message,
          ),
        );

        return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
