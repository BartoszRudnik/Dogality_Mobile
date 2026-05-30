import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/dog_training/presentation/cubit/dog_training_cubit.dart';
import 'package:dogality/features/dog_training/presentation/screen/dog_details_screen.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DogDetailsPage extends StatelessWidget {
  const DogDetailsPage({
    required this.dog,
    required this.breed,
    super.key,
  });

  final DogProfile dog;
  final Breed breed;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DogTrainingCubit>(
          create: (context) => sl<DogTrainingCubit>(),
        ),
        BlocProvider<PremiumCubit>(
          create: (context) => sl<PremiumCubit>()..load().ignore(),
        ),
      ],
      child: DogDetailsScreen(
        dog: dog,
        breed: breed,
      ),
    );
  }
}
