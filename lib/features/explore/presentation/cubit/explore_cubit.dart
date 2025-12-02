import 'package:dogality/core/services/analytics_service.dart';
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
    } on Exception catch (e) {
      emit(ExploreError('Failed to load breeds: $e'));
    }
  }

  Future<void> logComparison() async {
    final selected = getSelectedBreeds();
    if (selected.length == 2) {
      await analyticsService.logComparisonStarted(
        breedA: selected[0].name,
        breedB: selected[1].name,
      );
    }
  }

  void searchBreeds(String query) {
    final currentState = state;
    if (currentState is! ExploreLoaded) {
      return;
    }

    if (query.isEmpty) {
      emit(currentState.copyWith(filteredBreeds: currentState.allBreeds));
      return;
    }

    final filtered = currentState.allBreeds.where((breed) {
      return breed.name.toLowerCase().contains(query.toLowerCase());
    }).toList();

    emit(currentState.copyWith(filteredBreeds: filtered));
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
