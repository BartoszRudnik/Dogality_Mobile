import 'dart:async';

import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/storage_service.dart';
import 'package:dogality/features/explore/domain/entities/breed_filter.dart';
import 'package:dogality/features/history/domain/entities/quiz_result.dart';
import 'package:dogality/features/history/domain/repositories/breeds_history_repository.dart';
import 'package:dogality/features/history/domain/repositories/reports_history_repository.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_match.dart';
import 'package:dogality/features/quiz_session_history/domain/entities/quiz_session.dart';
import 'package:dogality/features/quiz_session_history/domain/repositories/quiz_session_history_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'explore_state.dart';

class ExploreCubit extends Cubit<ExploreState> {
  ExploreCubit({
    required this.repository,
    required this.analyticsService,
    required this.historyRepository,
    required this.reportsHistoryRepository,
    required this.quizSessionHistoryRepository,
    required this.storageService,
  }) : super(ExploreLoading()) {
    _loadBreeds().ignore();
  }

  final BreedsRepository repository;
  final AnalyticsService analyticsService;
  final BreedsHistoryRepository historyRepository;
  final ReportsHistoryRepository reportsHistoryRepository;
  final QuizSessionHistoryRepository quizSessionHistoryRepository;
  final StorageService storageService;

  StreamSubscription<List<QuizResult>>? _savedBreedsSubscription;
  StreamSubscription<List<QuizSession>>? _quizHistorySubscription;

  Future<void> _loadBreeds() async {
    try {
      final breeds = await repository.getBreeds();
      final sortedBreeds = List<Breed>.from(breeds)
        ..sort((first, second) => first.name.compareTo(second.name));
      emit(
        ExploreLoaded(
          allBreeds: sortedBreeds,
          filteredBreeds: sortedBreeds,
          recentlyViewedBreedIds: storageService.recentlyViewedBreedIds,
        ),
      );
      _watchSavedBreeds();
      _watchQuizHistory();
      _loadUnlockedReports().ignore();
    } on Object catch (_) {
      emit(const ExploreError());
    }
  }

  Future<void> retry() => _loadBreeds();

  /// Reloads presentation content after the app language changes. Filters are
  /// intentionally reset: a search phrase or filter result from the previous
  /// language must not leave the catalog apparently empty in the new one.
  Future<void> reloadForLocale() => _loadBreeds();

  void _watchSavedBreeds() {
    unawaited(_savedBreedsSubscription?.cancel());
    _savedBreedsSubscription = historyRepository.watchHistory().listen(
      (history) {
        final currentState = state;
        if (currentState is! ExploreLoaded) return;
        emit(
          currentState.copyWith(
            savedBreedIds: history
                .map((result) => result.topMatchBreed.id)
                .toSet(),
          ),
        );
      },
      onError: (_, _) {},
    );
  }

  void _watchQuizHistory() {
    unawaited(_quizHistorySubscription?.cancel());
    _quizHistorySubscription = quizSessionHistoryRepository
        .watchHistory()
        .listen(
          (sessions) {
            final currentState = state;
            if (currentState is! ExploreLoaded) return;

            emit(
              currentState.copyWith(
                latestQuizMatches: sessions.isEmpty
                    ? const []
                    : sessions.first.matches.take(3).toList(),
              ),
            );
          },
          onError: (_, _) {},
        );
  }

  Future<void> _loadUnlockedReports() async {
    try {
      final reports = await reportsHistoryRepository.getUnlockedBreedReports();
      final currentState = state;
      if (currentState is! ExploreLoaded) return;

      emit(
        currentState.copyWith(
          unlockedReportBreedIds: reports
              .map((report) => report.breedId)
              .toSet(),
        ),
      );
    } on Object {
      // The breed directory remains useful when personal report data is offline.
    }
  }

  Future<void> refreshPersonalLibrary() => _loadUnlockedReports();

  Future<void> recordRecentlyViewedBreed(String breedId) async {
    final recentlyViewedBreedIds = await storageService.addRecentlyViewedBreed(
      breedId,
    );
    final currentState = state;
    if (currentState is! ExploreLoaded) return;

    emit(
      currentState.copyWith(recentlyViewedBreedIds: recentlyViewedBreedIds),
    );
  }

  void searchBreeds(String query) {
    final currentState = state;
    if (currentState is! ExploreLoaded) {
      return;
    }

    final trimmedQuery = query.trim();
    if (currentState.searchQuery.trim().isEmpty && trimmedQuery.isNotEmpty) {
      analyticsService
          .logBreedSearchUsed(queryLength: trimmedQuery.length)
          .ignore();
    }

    final newState = currentState.copyWith(searchQuery: query);

    _applyFilters(newState);
  }

  void updateFilter(BreedFilter newFilter) {
    final currentState = state;
    if (currentState is! ExploreLoaded) {
      return;
    }

    analyticsService
        .logBreedFilterApplied(
          filtersCount: newFilter.labels.length,
          sort: newFilter.sort.name,
        )
        .ignore();

    final newState = currentState.copyWith(filter: newFilter);

    _applyFilters(newState);
  }

  void clearFilters() {
    final currentState = state;
    if (currentState is! ExploreLoaded) {
      return;
    }

    final newState = currentState.copyWith(filter: const BreedFilter());
    _applyFilters(newState);
  }

  void clearSearchAndFilters() {
    final currentState = state;
    if (currentState is! ExploreLoaded) return;

    _applyFilters(
      currentState.copyWith(
        searchQuery: '',
        filter: const BreedFilter(),
      ),
    );
  }

  void _applyFilters(ExploreLoaded currentState) {
    var result = List<Breed>.from(currentState.allBreeds);

    if (currentState.searchQuery.isNotEmpty) {
      final queryTerms = currentState.searchQuery
          .toLowerCase()
          .split(RegExp(r'\s+'))
          .where((term) => term.isNotEmpty)
          .toList();
      result = result.where((breed) {
        final searchableText =
            '${breed.name} ${breed.tags.join(' ')} '
                    '${breed.searchAliases.join(' ')}'
                .toLowerCase()
                .replaceAll('_', ' ');
        return queryTerms.every(searchableText.contains);
      }).toList();
    }

    final filter = currentState.filter;

    if (filter.isActive) {
      result = result.where((breed) {
        if (filter.maxEnergy != null &&
            breed.specs.energyLevel > filter.maxEnergy!) {
          return false;
        }

        if (filter.sizeFilter != null &&
            !filter.sizeFilter!.matches(breed.specs.size)) {
          return false;
        }

        for (final quickFilter in filter.quickFilters) {
          final matchesQuickFilter = switch (quickFilter) {
            BreedQuickFilter.apartmentFriendly =>
              breed.tags.contains('apartment') ||
                  breed.tags.contains('apartment_friendly'),
            BreedQuickFilter.familyFriendly =>
              breed.tags.contains('family') || breed.specs.kidsFriendly >= 4,
            BreedQuickFilter.quiet =>
              breed.tags.contains('quiet') || breed.specs.barkingLevel <= 2,
            BreedQuickFilter.lowGrooming => breed.specs.groomingNeeds <= 2,
            BreedQuickFilter.easyToTrain => breed.specs.trainability >= 4,
            BreedQuickFilter.warmClimate => breed.specs.heatTolerance >= 4,
            BreedQuickFilter.coldClimate => breed.specs.coldTolerance >= 4,
          };

          if (!matchesQuickFilter) return false;
        }

        return true;
      }).toList();
    }

    result.sort((first, second) => _compareBreeds(first, second, filter.sort));

    if (result.isEmpty && currentState.filteredBreeds.isNotEmpty) {
      analyticsService
          .logExploreEmptyResults(
            hasSearch: currentState.searchQuery.trim().isNotEmpty,
            filtersCount: filter.labels.length,
          )
          .ignore();
    }

    emit(currentState.copyWith(filteredBreeds: result));
  }

  int _compareBreeds(Breed first, Breed second, BreedSort sort) {
    switch (sort) {
      case BreedSort.alphabetical:
        return first.name.compareTo(second.name);
      case BreedSort.apartmentFriendly:
        final firstRank = _isApartmentFriendly(first) ? 0 : 1;
        final secondRank = _isApartmentFriendly(second) ? 0 : 1;
        return firstRank != secondRank
            ? firstRank.compareTo(secondRank)
            : first.name.compareTo(second.name);
      case BreedSort.beginnerFriendly:
        final firstScore =
            (first.specs.trainability * 2) -
            first.specs.energyLevel -
            first.specs.barkingLevel;
        final secondScore =
            (second.specs.trainability * 2) -
            second.specs.energyLevel -
            second.specs.barkingLevel;
        return firstScore != secondScore
            ? secondScore.compareTo(firstScore)
            : first.name.compareTo(second.name);
      case BreedSort.lowGrooming:
        return first.specs.groomingNeeds != second.specs.groomingNeeds
            ? first.specs.groomingNeeds.compareTo(second.specs.groomingNeeds)
            : first.name.compareTo(second.name);
    }
  }

  bool _isApartmentFriendly(Breed breed) =>
      breed.tags.contains('apartment') ||
      breed.tags.contains('apartment_friendly');

  Future<void> logComparison() async {
    final selected = getSelectedBreeds();
    if (selected.length == 2) {
      await analyticsService.logComparisonStarted(
        breedA: selected[0].name,
        breedB: selected[1].name,
        source: 'explore',
      );
    }
  }

  void toggleSelectionMode() {
    final currentState = state;
    if (currentState is! ExploreLoaded) return;

    final newMode = !currentState.isSelectionMode;
    if (newMode) {
      analyticsService.logComparisonModeStarted(source: 'explore').ignore();
    }
    emit(
      currentState.copyWith(
        isSelectionMode: newMode,
        selectedIds: newMode ? currentState.selectedIds : {},
      ),
    );
  }

  void startComparisonSelection() {
    final currentState = state;
    if (currentState is! ExploreLoaded) return;

    emit(currentState.copyWith(isSelectionMode: true, selectedIds: {}));
    analyticsService.logComparisonModeStarted(source: 'explore').ignore();
  }

  void completeComparisonSelection() {
    final currentState = state;
    if (currentState is! ExploreLoaded) return;

    emit(currentState.copyWith(isSelectionMode: false, selectedIds: {}));
  }

  void toggleBreedSelection(String breedId) {
    final currentState = state;
    if (currentState is! ExploreLoaded) return;

    final newSelection = Set<String>.from(currentState.selectedIds);

    if (newSelection.contains(breedId)) {
      newSelection.remove(breedId);
    } else {
      if (newSelection.length >= 2) {
        return;
      }
      newSelection.add(breedId);
    }

    emit(currentState.copyWith(selectedIds: newSelection));
    if (newSelection.contains(breedId)) {
      analyticsService
          .logComparisonBreedSelected(
            breedId: breedId,
            selectedCount: newSelection.length,
          )
          .ignore();
    }
  }

  List<Breed> getSelectedBreeds() {
    final currentState = state;
    if (currentState is! ExploreLoaded) return [];

    return currentState.allBreeds
        .where((b) => currentState.selectedIds.contains(b.id))
        .toList();
  }

  @override
  Future<void> close() async {
    await _savedBreedsSubscription?.cancel();
    await _quizHistorySubscription?.cancel();
    return super.close();
  }
}
