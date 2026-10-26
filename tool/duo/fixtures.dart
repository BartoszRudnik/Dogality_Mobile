// Development-only fixtures. Never imported by lib/main.dart.
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/core/services/review_service.dart';
import 'package:dogality/features/auth/domain/entities/user_entity.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/breed_details/presentation/cubit/breed_details_cubit.dart';
import 'package:dogality/features/breed_report/domain/entities/breed_report_personalization.dart';
import 'package:dogality/features/breed_report/presentation/cubit/breed_report_cubit.dart';
import 'package:dogality/features/explore/presentation/cubit/comparison_cubit.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

class CaptureAnalytics implements AnalyticsService {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

class CaptureReview implements ReviewService {
  int requests = 0;
  @override
  Future<void> requestReviewIfEligible(ReviewTrigger trigger) async {
    requests++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class CaptureStorage implements Storage {
  final _values = <String, dynamic>{};
  @override
  dynamic read(String key) => _values[key];
  @override
  Future<void> write(String key, dynamic value) async => _values[key] = value;
  @override
  Future<void> delete(String key) async => _values.remove(key);
  @override
  Future<void> clear() async => _values.clear();
  @override
  Future<void> close() async {}
}

class CaptureBreeds implements BreedsRepository {
  CaptureBreeds(this.breeds);
  final List<Breed> breeds;
  @override
  Future<List<Breed>> getBreeds() async => breeds;
  @override
  Future<Breed?> getBreedById(String id) async {
    for (final breed in breeds) {
      if (breed.id == id) return breed;
    }
    return null;
  }
}

class CaptureDetails extends Cubit<BreedDetailsState>
    implements BreedDetailsCubit {
  CaptureDetails() : super(BreedDetailsLoaded(isFavorite: false));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class CaptureReport extends Cubit<BreedReportState>
    implements BreedReportCubit {
  CaptureReport() : super(BreedReportMissing());
  int availabilityChecks = 0;
  @override
  Future<void> checkBreedReportAvailability(
    String id, [
    BreedReportPersonalization? personalization,
  ]) async {
    availabilityChecks++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class CaptureComparison extends Cubit<ComparisonState>
    implements ComparisonCubit {
  CaptureComparison() : super(ComparisonInitial());
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class CaptureExplore extends Cubit<ExploreState> implements ExploreCubit {
  CaptureExplore(List<Breed> breeds)
    : super(ExploreLoaded(allBreeds: breeds, filteredBreeds: breeds));
  @override
  void toggleSelectionMode() {
    final current = state as ExploreLoaded;
    emit(current.copyWith(isSelectionMode: !current.isSelectionMode));
  }

  @override
  void toggleBreedSelection(String id) {
    final current = state as ExploreLoaded;
    final ids = {...current.selectedIds};
    if (!ids.add(id)) ids.remove(id);
    emit(current.copyWith(selectedIds: ids));
  }

  @override
  void searchBreeds(String query) {
    final current = state as ExploreLoaded;
    emit(
      current.copyWith(
        searchQuery: query,
        filteredBreeds: current.allBreeds
            .where(
              (breed) => breed.name.toLowerCase().contains(query.toLowerCase()),
            )
            .toList(),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class CaptureDogs extends Cubit<DogProfileState> implements DogProfileCubit {
  CaptureDogs(List<DogProfile> dogs) : super(DogProfileLoaded(dogs: dogs));
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class CapturePremium extends Cubit<PremiumState> implements PremiumCubit {
  CapturePremium() : super(PremiumState.initial());
  @override
  Future<void> load() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class CaptureAuth extends Cubit<AuthState> implements AuthCubit {
  CaptureAuth()
    : super(
        const AuthState.authenticated(UserEntity(id: 'local-demo')),
      );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
