import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/utils/open_add_dog_sheet.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_empty_view.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_error_view.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_loaded_view.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_loading_view.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/premium/presentation/page/premium_paywall_page.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class MyDogsScreen extends HookWidget {
  const MyDogsScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    useEffect(
      () {
        context.read<PremiumCubit>().load().ignore();
        return null;
      },
      const [],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          context.l10n.myDogsTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      floatingActionButton: BlocBuilder<DogProfileCubit, DogProfileState>(
        builder: (context, state) {
          final dogs = switch (state) {
            DogProfileLoaded(:final dogs) ||
            DogProfileSaving(:final dogs) ||
            DogProfileDeleting(:final dogs) => dogs,
            _ => const <DogProfile>[],
          };
          if (dogs.isEmpty) return const SizedBox.shrink();

          return FloatingActionButton.extended(
            onPressed: () async {
              final profileState = context.read<DogProfileCubit>().state;
              final dogs = switch (profileState) {
                DogProfileLoaded(:final dogs) ||
                DogProfileSaving(:final dogs) ||
                DogProfileDeleting(:final dogs) => dogs,
                _ => const <DogProfile>[],
              };
              final ownedDogsCount = dogs
                  .where((dog) => !dog.isConsidering)
                  .length;
              final hasPremium = context.read<PremiumCubit>().state.hasAccess;

              if (!canAddAnotherDog(
                dogsCount: ownedDogsCount,
                hasPremium: hasPremium,
              )) {
                final choice = await _showAdditionalProfileChoice(context);

                if (!context.mounted || choice == null) return;

                if (choice == _AdditionalProfileChoice.considering) {
                  await openAddDogSheet(
                    context,
                    initialIsConsidering: true,
                    lockToConsidering: true,
                  );
                } else {
                  await sl<AnalyticsService>().logMyDogsSecondDogLocked();
                  if (!context.mounted) return;

                  final result = await Navigator.of(context).push<bool>(
                    MaterialPageRoute<bool>(
                      builder: (_) =>
                          const PremiumPaywallPage(source: 'add_another_dog'),
                    ),
                  );

                  if (result == true && context.mounted) {
                    await openAddDogSheet(context);
                  }
                }

                return;
              }

              await openAddDogSheet(context);
            },
            label: Text(context.l10n.myDogsAddAnother),
            icon: const Icon(Icons.add),
            backgroundColor: AppColors.primary,
          );
        },
      ),
      body: SafeArea(
        child: BlocBuilder<DogProfileCubit, DogProfileState>(
          builder: (context, state) {
            return switch (state) {
              DogProfileInitial() ||
              DogProfileLoading() => const MyDogsLoadingView(),
              DogProfileLoaded(:final dogs) || DogProfileSaving(:final dogs) =>
                dogs.isEmpty
                    ? MyDogsEmptyView(
                        isSaving: state is DogProfileSaving,
                        onAddDog: () => openAddDogSheet(context),
                      )
                    : MyDogsLoadedView(
                        dogs: dogs,
                        isSaving: state is DogProfileSaving,
                      ),
              DogProfileError(:final message) => MyDogsErrorView(
                message: message,
              ),
              DogProfileDeleting(:final dogs, :final deletingDogId) =>
                dogs.isEmpty
                    ? MyDogsEmptyView(
                        isSaving: deletingDogId.isNotEmpty,
                        onAddDog: () => openAddDogSheet(context),
                      )
                    : MyDogsLoadedView(
                        dogs: dogs,
                        isSaving: deletingDogId.isNotEmpty,
                      ),
            };
          },
        ),
      ),
    );
  }

  bool canAddAnotherDog({
    required int dogsCount,
    required bool hasPremium,
  }) {
    if (hasPremium) return true;

    return dogsCount < 1;
  }

  Future<_AdditionalProfileChoice?> _showAdditionalProfileChoice(
    BuildContext context,
  ) => showModalBottomSheet<_AdditionalProfileChoice>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add another profile',
              style: Theme.of(sheetContext).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Your free dog profile is already in use. You can still explore routines for breeds you are considering.',
            ),
            const SizedBox(height: 20),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.favorite_border),
              title: const Text('Explore another breed'),
              subtitle: const Text(
                'Free planning profile · no progress tracking',
              ),
              onTap: () => Navigator.of(sheetContext).pop(
                _AdditionalProfileChoice.considering,
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: () => Navigator.of(sheetContext).pop(
                _AdditionalProfileChoice.premiumDog,
              ),
              icon: const Icon(Icons.lock_outline),
              label: const Text('Add another dog with Premium'),
            ),
          ],
        ),
      ),
    ),
  );
}

enum _AdditionalProfileChoice { considering, premiumDog }
