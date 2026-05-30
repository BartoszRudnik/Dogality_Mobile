import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/screen/my_dogs_screen.dart';
import 'package:dogality/features/premium/presentation/cubit/premium_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyDogsPage extends StatelessWidget {
  const MyDogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state.status != AuthStatus.authenticated) {
          return const SizedBox.shrink();
        }

        final userId = state.user.id;

        return MultiBlocProvider(
          providers: [
            BlocProvider(
              key: ValueKey(userId),
              create: (_) => sl<DogProfileCubit>()..watchProfiles(userId).ignore(),
            ),
            BlocProvider<PremiumCubit>(
              create: (context) => sl<PremiumCubit>()..load().ignore(),
            ),
          ],
          child: const MyDogsScreen(),
        );
      },
    );
  }
}
