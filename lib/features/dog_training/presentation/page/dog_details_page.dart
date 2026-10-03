import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/dog_training/presentation/cubit/dog_training_cubit.dart';
import 'package:dogality/features/dog_training/presentation/screen/dog_details_screen.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DogDetailsPage extends StatelessWidget {
  const DogDetailsPage({
    required this.dogId,
    required this.breed,
    super.key,
  });

  final String dogId;
  final Breed breed;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DogTrainingCubit>(
          create: (context) => sl<DogTrainingCubit>(),
        ),
      ],
      child: BlocListener<DogProfileCubit, DogProfileState>(
        listenWhen: (_, state) =>
            state is DogProfileLoaded &&
            !state.dogs.any((dog) => dog.id == dogId),
        listener: (context, _) {
          if (ModalRoute.of(context)?.isCurrent == true) {
            Navigator.of(context).pop();
          }
        },
        child: DogDetailsScreen(dogId: dogId, breed: breed),
      ),
    );
  }
}
