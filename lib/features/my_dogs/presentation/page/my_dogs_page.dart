import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/auth/presentation/pages/login_page.dart';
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
          return Scaffold(
            appBar: AppBar(title: const Text('My Dogs'), centerTitle: true),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🐾', style: TextStyle(fontSize: 56)),
                    const SizedBox(height: 16),
                    Text(
                      'Your dog’s progress, in one place.',
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Save personalised training, daily routines and milestones for every dog you care about.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const LoginPage(analyticsSource: 'my_dogs'),
                        ),
                      ),
                      child: const Text('Sign in to add your dog'),
                    ),
                    const SizedBox(height: 8),
                    const Text('Your first dog and starter plan are free.'),
                  ],
                ),
              ),
            ),
          );
        }

        return KeyedSubtree(
          key: ValueKey(userId),
          child: BlocProvider<DogProfileCubit>(
            create: (_) =>
                sl<DogProfileCubit>()..watchProfiles(userId).ignore(),
            child: const MyDogsScreen(),
          ),
        );
      },
    );
  }
}
