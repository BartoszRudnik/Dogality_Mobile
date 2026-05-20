import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_empty_view.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_error_view.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_loaded_view.dart';
import 'package:dogality/features/my_dogs/presentation/widget/my_dogs_loading_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyDogsScreen extends StatelessWidget {
  const MyDogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<DogProfileCubit, DogProfileState>(
          builder: (context, state) {
            print(state);

            return switch (state) {
              DogProfileInitial() || DogProfileLoading() => const MyDogsLoadingView(),
              DogProfileLoaded(:final dogs) || DogProfileSaving(:final dogs) =>
                dogs.isEmpty
                    ? MyDogsEmptyView(isSaving: state is DogProfileSaving)
                    : MyDogsLoadedView(dogs: dogs, isSaving: state is DogProfileSaving),
              DogProfileError(:final message) => MyDogsErrorView(message: message),
            };
          },
        ),
      ),
    );
  }
}
