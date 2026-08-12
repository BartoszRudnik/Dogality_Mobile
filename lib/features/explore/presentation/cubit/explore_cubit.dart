import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/explore/domain/entities/breed_filter.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'explore_state.dart';

class ExploreCubit extends Cubit<ExploreState> {
  ExploreCubit({required this.repository, required this.analyticsService})
    : super(ExploreLoading()) {
    _loadBreeds().ignore();
  }

  final BreedsRepository repository;
  final AnalyticsService analyticsService;

  Future<void> _loadBreeds() async {
    try {
      final breeds = await repository.getBreeds();
      breeds.sort((a, b) => a.name.compareTo(b.name));

      emit(ExploreLoaded(allBreeds: breeds, filteredBreeds: breeds));
    } on Object catch (_) {
      emit(const ExploreError());
    }
  }

  Future<void> retry() => _loadBreeds();

  void searchBreeds(String query) {
    final currentState = state;
    if (currentState is! ExploreLoaded) {
      return;
    }

    final newState = currentState.copyWith(searchQuery: query);

    _applyFilters(newState);
  }

  void updateFilter(BreedFilter newFilter) {
    final currentState = state;
    if (currentState is! ExploreLoaded) {
      return;
    }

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
    var result = currentState.allBreeds;

    if (currentState.searchQuery.isNotEmpty) {
      final q = currentState.searchQuery.toLowerCase();
      result = result
          .where((breed) => breed.name.toLowerCase().contains(q))
          .toList();
    }

    final filter = currentState.filter;

    if (filter.isActive) {
      result = result.where((breed) {
        if (filter.minProtectiveness != null &&
            breed.specs.protectiveness < filter.minProtectiveness!) {
          return false;
        }

        if (filter.maxEnergy != null &&
            breed.specs.energyLevel > filter.maxEnergy!) {
          return false;
        }

        if (filter.sizeFilter != null &&
            !filter.sizeFilter!.matches(breed.specs.size)) {
          return false;
        }

        return true;
      }).toList();
    }

    emit(currentState.copyWith(filteredBreeds: result));
  }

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
  }

  List<Breed> getSelectedBreeds() {
    final currentState = state;
    if (currentState is! ExploreLoaded) return [];

    return currentState.allBreeds
        .where((b) => currentState.selectedIds.contains(b.id))
        .toList();
  }
}
