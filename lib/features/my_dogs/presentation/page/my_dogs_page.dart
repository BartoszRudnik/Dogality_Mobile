import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/auth/presentation/pages/login_page.dart';
import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:dogality/features/my_dogs/presentation/cubit/dog_profile_cubit.dart';
import 'package:dogality/features/my_dogs/presentation/screen/my_dogs_screen.dart';
import 'package:dogality/l10n/l10n.dart';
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
            appBar: AppBar(
              title: Text(context.l10n.myDogsTitle),
              centerTitle: true,
            ),
            body: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Dogi(
                        mood: DogiMood.idle,
                        screen: 'my_dogs_guest',
                        contextName: 'dogs_empty',
                        size: 120,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        context.l10n.myDogsGuestTitle,
                        style: Theme.of(context).textTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        context.l10n.myDogsGuestDescription,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const LoginPage(analyticsSource: 'my_dogs'),
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                          ),
                          child: Text(
                            context.l10n.myDogsSignIn,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.l10n.myDogsFirstDogFree,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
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
