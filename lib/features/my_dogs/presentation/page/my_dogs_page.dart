import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/screen/my_dogs_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class MyDogsPage extends HookWidget {
  const MyDogsPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state.status == AuthStatus.authenticated) {
          return HookBuilder(
            builder: (context) {
              final userId = useMemoized(
                () => context.read<AuthCubit>().state.user.id,
              );

              return BlocProvider<DogProfileCubit>(
                create: (context) => sl<DogProfileCubit>()
                  ..watchProfiles(
                    userId,
                  ).ignore(),
                child: const MyDogsScreen(),
              );
            },
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }
}
