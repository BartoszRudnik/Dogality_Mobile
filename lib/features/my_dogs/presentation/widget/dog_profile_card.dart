import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/dog_training/presentation/page/dog_details_page.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_card_avatar.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_card_menu.dart';
import 'package:dogality/features/my_dogs/presentation/widget/dog_profile_match_badge.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_loading_view.dart';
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
        final scaffoldMessenger = ScaffoldMessenger.of(context);

        final breed = breedFuture.data;

        if (breed != null) {
          final dogProfileCubit = context.read<DogProfileCubit>();

          await navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => BlocProvider.value(
                value: dogProfileCubit,
                child: DogDetailsPage(
                  dogId: dog.id,
                  breed: breed,
                ),
              ),
              settings: const RouteSettings(name: 'DogDetailsPage'),
            ),
          );
        } else {
          scaffoldMessenger.showSnackBar(
            const SnackBar(
              content: Text('Could not find your breed'),
              backgroundColor: AppColors.error,
            ),
          );
        }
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
    final age = dog.ageInYears;

    if (age != null) return '${dog.breedName} · $age ${_yearLabel(age)}';

    return dog.breedName;
  }

  String _yearLabel(int age) => age == 1 ? 'year' : 'years';
}
