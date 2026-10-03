import 'dart:async';
import 'dart:io';

import 'package:dogality/core/errors/failures.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/utils/result.dart';
import 'package:dogality/features/my_dogs/domain/entities/behavior_scores.dart';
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
  List<DogProfile>? _latestDogs;
  bool _deleteInFlight = false;

  Future<void> watchProfiles(String userId) async {
    emit(DogProfileLoading());

    await _subscription?.cancel();

    _subscription = _watchDogProfiles(userId).listen(
      (dogs) {
        _latestDogs = dogs;
        // Firestore publishes an optimistic local deletion before the server
        // acknowledges it. Keep the route/profile until deleteDog succeeds.
        if (!isClosed && !_deleteInFlight) emit(DogProfileLoaded(dogs: dogs));
      },
      onError: (Object e, _) {
        if (!isClosed && !_deleteInFlight) {
          emit(DogProfileError(message: e.toString()));
        }
      },
    );
  }

  Future<bool> saveDog({
    required String requestId,
    required String userId,
    required String breedId,
    required String breedName,
    required String name,
    DateTime? birthDate,
    String? approximateAge,
    int? matchPercent,
    String? quizSessionId,
    File? photo,
    String? trainingFocus,
    bool isConsidering = false,
    String? ownerExperience,
    int? dailyTrainingMinutes,
    String? homeEnvironment,
    DogProfile? existingDog,
  }) async {
    final currentDogs = _dogsFromState();

    emit(
      DogProfileSaving(
        dogs: currentDogs,
      ),
    );

    final breedData = await _breedsRepository.getBreedById(breedId);

    final profile = DogProfile(
      id: existingDog?.id ?? '',
      userId: userId,
      breedId: breedId,
      breedName: breedName,
      name: name,
      breedImageEndpointUrl:
          breedData?.imageUrlEndpoint ??
          existingDog?.breedImageEndpointUrl ??
          '',
      birthDate: birthDate,
      approximateAge: approximateAge,
      matchPercent: matchPercent,
      quizSessionId: quizSessionId,
      createdAt: existingDog?.createdAt ?? DateTime.now(),
      completedSessionIds: existingDog?.completedSessionIds ?? const [],
      currentStreak: existingDog?.currentStreak ?? 0,
      longestStreak: existingDog?.longestStreak ?? 0,
      lastSessionDate: existingDog?.lastSessionDate,
      xp: existingDog?.xp ?? 0,
      behaviorScores: existingDog?.behaviorScores ?? const BehaviorScores(),
      trainingFocus: trainingFocus,
      isConsidering: isConsidering,
      ownerExperience: ownerExperience,
      dailyTrainingMinutes: dailyTrainingMinutes,
      homeEnvironment: homeEnvironment,
    );

    final result = await _saveDogProfile(profile, requestId: requestId);

    switch (result) {
      case Success(value: final dogProfile):
        if (existingDog == null && !isConsidering) {
          try {
            await _analyticsService.logDogAdded(dogId: dogProfile.id);
          } on Exception catch (_) {}
        }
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
            requiresPremium: failure is QuotaFailure,
          ),
        );
        return false;
    }
  }

  Future<bool> deleteDog(String userId, String dogId) async {
    if (isClosed || _deleteInFlight) return false;
    final currentDogs = _dogsFromState();
    _deleteInFlight = true;

    emit(
      DogProfileDeleting(
        dogs: currentDogs,
        deletingDogId: dogId,
      ),
    );

    Result<void, AppFailure> result;
    try {
      result = await _deleteDogProfile(userId, dogId);
    } on Exception {
      result = const Failure(ServerFailure('Could not delete the profile.'));
    }
    _deleteInFlight = false;
    if (isClosed) return result is Success<void, AppFailure>;

    switch (result) {
      case Success(value: _):
        emit(
          DogProfileLoaded(
            dogs: (_latestDogs ?? currentDogs)
                .where((dog) => dog.id != dogId)
                .toList(),
          ),
        );
        return true;
      case Failure():
        final latest = _latestDogs ?? currentDogs;
        emit(
          DogProfileLoaded(
            dogs: [
              ...latest,
              if (!latest.any((dog) => dog.id == dogId))
                ...currentDogs.where((dog) => dog.id == dogId),
            ],
          ),
        );
        return false;
    }
  }

  List<DogProfile> _dogsFromState() => switch (state) {
    DogProfileLoaded(:final dogs) ||
    DogProfileSaving(:final dogs) ||
    DogProfileDeleting(:final dogs) => dogs,
    _ => const [],
  };

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
