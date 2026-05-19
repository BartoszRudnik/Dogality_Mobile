import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/screen/my_dogs_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyDogsPage extends StatelessWidget {
  const MyDogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthCubit>().state.user.id;

    return BlocProvider<DogProfileCubit>(
      create: (context) => sl<DogProfileCubit>()
        ..watchProfiles(
          userId,
        ).ignore(),
      child: const MyDogsScreen(),
    );
  }
}
