import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/analytics_service.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/utils/open_add_dog_sheet.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_empty_view.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_error_view.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_loaded_view.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_loading_view.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/premium/presentation/page/premium_paywall_page.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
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
          'My Dogs',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final dogsCount = (context.read<DogProfileCubit>().state as DogProfileLoaded).dogs.length;
          final hasPremium = context.read<PremiumCubit>().state.hasAccess;

          if (!canAddAnotherDog(dogsCount: dogsCount, hasPremium: hasPremium)) {
            final navigator = Navigator.of(context);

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
              await openAddDogSheet(context);
            }

            return;
          }

          await openAddDogSheet(context);
        },
        label: const Text('Add another Dog'),
        icon: const Icon(Icons.add),
        backgroundColor: AppColors.primary,
      ),
      body: SafeArea(
        child: BlocBuilder<DogProfileCubit, DogProfileState>(
          builder: (context, state) {
            return switch (state) {
              DogProfileInitial() || DogProfileLoading() => const MyDogsLoadingView(),
              DogProfileLoaded(:final dogs) || DogProfileSaving(:final dogs) =>
                dogs.isEmpty
                    ? MyDogsEmptyView(isSaving: state is DogProfileSaving)
                    : MyDogsLoadedView(dogs: dogs, isSaving: state is DogProfileSaving),
              DogProfileError(:final message) => MyDogsErrorView(message: message),
              DogProfileDeleting(:final dogs, :final deletingDogId) =>
                dogs.isEmpty
                    ? MyDogsEmptyView(isSaving: deletingDogId.isNotEmpty)
                    : MyDogsLoadedView(dogs: dogs, isSaving: deletingDogId.isNotEmpty),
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
}
