import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/breed_details/presentation/cubit/breed_details_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/widget/add_dog_bottom_sheet.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/premium/presentation/page/premium_paywall_page.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class BreedDetailsFAB extends HookWidget {
  const BreedDetailsFAB({
    required this.breed,
    this.analyticsSource = 'breed_details',
    super.key,
  });

  final Breed breed;
  final String analyticsSource;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOpen = useState(false);

    return BlocBuilder<BreedDetailsCubit, BreedDetailsState>(
      builder: (context, state) {
        final isFav = state is BreedDetailsLoaded && state.isFavorite;

        Future<void> closeMenu() async {
          isOpen.value = false;
        }

        Future<void> toggleMenu() async {
          isOpen.value = !isOpen.value;
        }

        Future<void> onSaveBreedTap() async {
          final cubit = context.read<BreedDetailsCubit>();
          final scaffoldMessenger = ScaffoldMessenger.of(context);
          final wasFavorite = isFav;

          await closeMenu();
          await cubit.toggleFavorite();

          final isNowFavorite =
              cubit.state is BreedDetailsLoaded &&
              (cubit.state as BreedDetailsLoaded).isFavorite;
          if (!wasFavorite &&
              isNowFavorite &&
              analyticsSource.startsWith('explore')) {
            sl<AnalyticsService>()
                .logBreedSavedFromExplore(
                  breedId: breed.id,
                  source: analyticsSource,
                )
                .ignore();
          }

          if (!context.mounted) return;

          scaffoldMessenger
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                content: Text(
                  wasFavorite
                      ? context.l10n.breedDetailsRemovedSaved
                      : context.l10n.breedDetailsSaved,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                behavior: SnackBarBehavior.fixed,
                backgroundColor: AppColors.success,
              ),
            );
        }

        Future<void> onAddMyDogTap() async {
          final userId = context.read<AuthCubit>().state.user.id;
          final hasPremium = context.read<PremiumCubit>().state.hasAccess;
          final navigator = Navigator.of(context);

          await closeMenu();

          final dogCubit = sl<DogProfileCubit>()
            ..watchProfiles(userId).ignore();

          await dogCubit.stream.firstWhere(
            (s) => s is DogProfileLoaded || s is DogProfileError,
          );

          final dogsCount = dogCubit.state is DogProfileLoaded
              ? (dogCubit.state as DogProfileLoaded).dogs.length
              : 0;

          if (!canAddAnotherDog(dogsCount: dogsCount, hasPremium: hasPremium)) {
            await sl<AnalyticsService>().logMyDogsSecondDogLocked();

            final result = await navigator.push<bool>(
              MaterialPageRoute<bool>(
                builder: (_) => const PremiumPaywallPage(),
              ),
            );

            await sl<AnalyticsService>().logMyDogsPaywallViewed(
              source: 'add_another_dog',
            );

            if (result == true && context.mounted) {
              await showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => BlocProvider<DogProfileCubit>.value(
                  value: dogCubit,
                  child: AddDogBottomSheet(
                    prefilledBreedId: breed.id,
                    prefilledBreedName: breed.name,
                  ),
                ),
              );
            } else {
              await dogCubit.close();
            }

            return;
          }

          if (context.mounted) {
            await showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => BlocProvider<DogProfileCubit>.value(
                value: dogCubit,
                child: AddDogBottomSheet(
                  prefilledBreedId: breed.id,
                  prefilledBreedName: breed.name,
                ),
              ),
            );
          }

          await dogCubit.close();
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IgnorePointer(
              ignoring: !isOpen.value,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                opacity: isOpen.value ? 1 : 0,
                child: AnimatedSlide(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  offset: isOpen.value ? Offset.zero : const Offset(0, 0.12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _FabMenuAction(
                        icon: Icons.pets_outlined,
                        label: context.l10n.breedDetailsAddMyDog,
                        backgroundColor: AppColors.secondary,
                        onTap: onAddMyDogTap,
                      ),
                      const SizedBox(height: 16),
                      _FabMenuAction(
                        icon: isFav ? Icons.favorite : Icons.favorite_border,
                        label: isFav
                            ? context.l10n.breedDetailsRemoveSaved
                            : context.l10n.breedDetailsSaveBreed,
                        backgroundColor: isFav
                            ? AppColors.error
                            : AppColors.secondary,
                        onTap: onSaveBreedTap,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            FloatingActionButton.extended(
              onPressed: toggleMenu,
              extendedPadding: const EdgeInsets.all(20),
              backgroundColor: AppColors.secondary,
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  isOpen.value ? Icons.close : Icons.more_vert_outlined,
                  key: ValueKey('${isOpen.value}_$isFav'),
                ),
              ),
              label: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Text(
                  isOpen.value
                      ? context.l10n.breedDetailsClose
                      : context.l10n.breedDetailsActions,
                  key: ValueKey('${isOpen.value}_$isFav'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  bool canAddAnotherDog({
    required int dogsCount,
    required bool hasPremium,
  }) {
    if (hasPremium) return true;

    return dogsCount < 1;
  }
}

class _FabMenuAction extends StatelessWidget {
  const _FabMenuAction({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: backgroundColor,
      elevation: 6,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: theme.textTheme.labelLarge!.copyWith(
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
