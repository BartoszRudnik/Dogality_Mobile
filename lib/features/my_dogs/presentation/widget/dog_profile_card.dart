import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/dog_training/presentation/page/dog_details_page.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_card_avatar.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_card_menu.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_match_badge.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_loading_view.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/quiz/domain/entities/breed_specs.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class DogProfileCard extends HookWidget {
  const DogProfileCard({
    required this.dog,
    super.key,
  });

  final DogProfile dog;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final breedFuture = useFuture(
      useMemoized(() => sl<BreedsRepository>().getBreedById(dog.breedId)),
    );

    if (breedFuture.connectionState == ConnectionState.waiting) {
      return const DogCardSkeleton();
    }

    return InkWell(
      onTap: () async {
        final navigator = Navigator.of(context);
        final breed = breedFuture.data;
        final dogProfileCubit = context.read<DogProfileCubit>();

        await navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => BlocProvider.value(
              value: dogProfileCubit,
              child: DogDetailsPage(
                dogId: dog.id,
                breed: breed ?? _genericBreedForMixedDog(dog),
              ),
            ),
            settings: const RouteSettings(name: 'DogDetailsPage'),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(16),
              ),
              child: DogProfileCardAvatar(
                dog: dog,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dog.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _subtitle(dog),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                      ),
                    ),
                    if (dog.matchPercent != null) ...[
                      const SizedBox(height: 8),
                      DogProfileMatchBadge(
                        percent: dog.matchPercent!,
                      ),
                    ],
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.play_circle_outline,
                            color: AppColors.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              dog.isConsidering
                                  ? 'Explore the training routine this breed needs'
                                  : dog.trainingFocus == null
                                  ? 'Set your first 7-day training focus'
                                  : 'Today: ${_focusLabel(dog.trainingFocus!)} · continue',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: DogProfileCardMenu(
                dog: dog,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _subtitle(DogProfile dog) {
    if (dog.isConsidering) return 'Considering · ${dog.breedName}';

    final age = dog.ageInYears;

    if (age != null) return '${dog.breedName} · $age ${_yearLabel(age)}';
    if (dog.approximateAge != null) {
      return '${dog.breedName} · ${_approximateAgeLabel(dog.approximateAge!)}';
    }

    return dog.breedName;
  }

  String _yearLabel(int age) => age == 1 ? 'year' : 'years';

  String _approximateAgeLabel(String age) => switch (age) {
    'puppy' => 'Puppy',
    'young' => 'Young adult',
    'adult' => 'Adult',
    'senior' => 'Senior',
    _ => 'Age unknown',
  };

  String _focusLabel(String focus) => switch (focus) {
    'leash' => 'Leash walking',
    'recall' => 'Recall',
    'barking' => 'Calm at home',
    'anxiety' => 'Confidence',
    'obedience' => 'Focus',
    _ => 'Your training plan',
  };

  Breed _genericBreedForMixedDog(DogProfile dog) => Breed(
    id: dog.breedId,
    name: dog.breedName,
    apiBreedKey: '',
    description: 'A general training profile for ${dog.name}.',
    tags: const [],
    imageUrlEndpoint: dog.breedImageEndpointUrl,
    specs: const BreedSpecs(
      energyLevel: 3,
      size: 3,
      trainability: 3,
      barkingLevel: 3,
      groomingNeeds: 3,
      coldTolerance: 3,
      heatTolerance: 3,
      kidsFriendly: 3,
      independenceLevel: 3,
      protectiveness: 3,
    ),
  );
}
