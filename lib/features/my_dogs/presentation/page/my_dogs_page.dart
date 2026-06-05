import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/screen/my_dogs_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyDogsPage extends StatelessWidget {
  const MyDogsPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthCubit, AuthState, String?>(
      selector: (state) {
        if (state.status != AuthStatus.authenticated) return null;

        return state.user.id;
      },
      builder: (context, userId) {
        if (userId == null) {
          return const SizedBox.shrink();
        }

        return KeyedSubtree(
          key: ValueKey(userId),
          child: BlocProvider<DogProfileCubit>(
            create: (_) => sl<DogProfileCubit>()..watchProfiles(userId).ignore(),
            child: const MyDogsScreen(),
          ),
        );
      },
    );
  }
}
