import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/dog_training/presentation/cubit/dog_training_cubit.dart';
import 'package:dogality/features/dog_training/presentation/screen/dog_profile_screen.dart';
import 'package:dogality/features/my_dogs/domain/entities/dog_profile.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DogProfilePage extends StatelessWidget {
  const DogProfilePage({
    required this.dog,
    required this.breed,
    super.key,
  });

  final DogProfile dog;
  final Breed breed;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DogTrainingCubit>(
      create: (context) => sl(),
      child: DogProfileScreen(
        dog: dog,
        breed: breed,
      ),
    );
  }
}
