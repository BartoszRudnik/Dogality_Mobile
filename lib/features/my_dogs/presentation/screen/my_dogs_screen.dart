import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/utils/open_add_dog_sheet.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_empty_view.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_error_view.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_loaded_view.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_loading_view.dart';
import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyDogsScreen extends StatelessWidget {
  const MyDogsScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Dogs',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => openAddDogSheet(context),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add,
                color: AppColors.primary,
                size: 24,
              ),
            ),
          ),
        ],
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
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
}
