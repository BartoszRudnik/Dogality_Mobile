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
import 'package:dogality/l10n/l10n.dart';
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
    final languageCode = Localizations.localeOf(context).languageCode;

    final breedFuture = useFuture(
      useMemoized(
        () => sl<BreedsRepository>().getBreedById(dog.breedId),
        [dog.breedId, languageCode],
      ),
    );

    if (breedFuture.connectionState == ConnectionState.waiting) {
      return const DogCardSkeleton();
    }

    return LayoutBuilder(
      builder: (context, viewport) {
        final compact = viewport.maxWidth < 360;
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
                    breed: breed ?? _genericBreedForMixedDog(context, dog),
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
                  child: SizedBox(
                    width: compact ? 64 : 90,
                    child: DogProfileCardAvatar(
                      dog: dog,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(compact ? 12 : 16),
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
                          _subtitle(
                            context,
                            dog,
                            breedFuture.data?.name ??
                                (dog.breedId == 'mixed_unknown'
                                    ? context.l10n.breedPickerMixed
                                    : dog.breedName),
                          ),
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
                                      ? context.l10n.myDogsExploreRoutine
                                      : dog.trainingFocus == null
                                      ? context.l10n.myDogsSetFirstFocus
                                      : context.l10n.myDogsTodayFocus(
                                          _focusLabel(
                                            context,
                                            dog.trainingFocus!,
                                          ),
                                        ),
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
                  child: SizedBox(
                    width: compact ? 44 : 48,
                    child: DogProfileCardMenu(
                      dog: dog,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _subtitle(BuildContext context, DogProfile dog, String breedName) {
    if (dog.isConsidering) {
      return context.l10n.myDogsConsideringBreed(breedName);
    }

    final age = dog.ageInYears;

    if (age != null) return context.l10n.trainingBreedAge(breedName, age);
    if (dog.approximateAge != null) {
      return '$breedName · ${_approximateAgeLabel(context, dog.approximateAge!)}';
    }

    return breedName;
  }

  String _approximateAgeLabel(BuildContext context, String age) =>
      switch (age) {
        'puppy' => context.l10n.addDogAgePuppy,
        'young' => context.l10n.addDogAgeYoung,
        'adult' => context.l10n.addDogAgeAdult,
        'senior' => context.l10n.addDogAgeSenior,
        _ => context.l10n.trainingAgeUnknown,
      };

  String _focusLabel(BuildContext context, String focus) => switch (focus) {
    'leash' => context.l10n.addDogFocusLeash,
    'recall' => context.l10n.addDogFocusRecall,
    'barking' => context.l10n.addDogFocusBarking,
    'anxiety' => context.l10n.addDogFocusAnxiety,
    'obedience' => context.l10n.addDogFocusObedience,
    _ => context.l10n.myDogsTrainingPlan,
  };

  Breed _genericBreedForMixedDog(BuildContext context, DogProfile dog) => Breed(
    id: dog.breedId,
    name: dog.breedId == 'mixed_unknown'
        ? context.l10n.breedPickerMixed
        : dog.breedName,
    apiBreedKey: '',
    description: context.l10n.myDogsMixedBreedProfileDescription(dog.name),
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
