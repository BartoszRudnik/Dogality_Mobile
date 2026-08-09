import 'package:collection/collection.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/features/history/domain/entities/quiz_result.dart';
import 'package:dogality/features/history/domain/repositories/breeds_history_repository.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'breed_details_state.dart';

class BreedDetailsCubit extends Cubit<BreedDetailsState> {
  BreedDetailsCubit({
    required this.analyticsService,
    required this.reviewService,
    required this.historyRepository,
    required this.breed,
    required this.matchPercentage,
  }) : super(BreedDetailsInitial()) {
    _checkIfFavorite().ignore();
  }
  final AnalyticsService analyticsService;
  final ReviewService reviewService;
  final BreedsHistoryRepository historyRepository;
  final Breed breed;
  final int matchPercentage;

  Future<void> _checkIfFavorite() async {
    final history = await historyRepository.watchHistory().first;

    try {
      final existingEntry = history.firstWhereOrNull(
        (e) => e.topMatchBreed.id == breed.id,
      );

      if (existingEntry == null) {
        emit(BreedDetailsLoaded(isFavorite: false));
      } else {
        emit(
          BreedDetailsLoaded(
            isFavorite: true,
            favoriteId: existingEntry.id,
          ),
        );
      }
    } on Exception catch (_) {
      emit(BreedDetailsLoaded(isFavorite: false));
    }
  }

  Future<void> toggleFavorite() async {
    final currentState = state;

    if (currentState is! BreedDetailsLoaded) return;

    if (currentState.isFavorite) {
      if (currentState.favoriteId != null) {
        await historyRepository.deleteResult(currentState.favoriteId!);

        await analyticsService.logBreedRemoved(
          breedName: breed.apiBreedKey,
        );

        emit(BreedDetailsLoaded(isFavorite: false));
      }
    } else {
      final newId = await historyRepository.saveResult(
        QuizResult(
          date: DateTime.now(),
          topMatchBreed: breed,
          matchPercentage: matchPercentage,
        ),
      );

      await analyticsService.logBreedSaved(breedName: breed.apiBreedKey);
      await reviewService.requestReviewIfEligible(ReviewTrigger.topMatchSaved);

      emit(BreedDetailsLoaded(isFavorite: true, favoriteId: newId));
    }
  }
}
