import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/core/services/storage_service.dart';
import 'package:dogality/core/services/update_service.dart';
import 'package:dogality/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dogality/features/home/presentation/page/force_update_page.dart';
import 'package:dogality/features/home/presentation/page/main_wrapper_page.dart';
import 'package:dogality/features/onboarding/presentation/page/onboarding_page.dart';
import 'package:dogality/features/theme/presentation/constants/app_theme.dart';
import 'package:dogality/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class DogalityApp extends StatelessWidget {
  const DogalityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(
          create: (context) => sl<ThemeCubit>(),
        ),
        BlocProvider<AuthCubit>(
          create: (context) => sl<AuthCubit>(),
        ),
      ],
      child: const DogalityAppContent(),
    );
  }
}

class DogalityAppContent extends HookWidget {
  const DogalityAppContent({super.key});

  @override
  Widget build(BuildContext context) {
    final seenOnboarding = sl<StorageService>().isOnboardingSeen;
    final updateService = sl<UpdateService>();

    final isUpdateRequired = useMemoized(updateService.isUpdateRequired);

    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeModeState) {
        return GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: MaterialApp(
            title: 'Dogality',
            debugShowCheckedModeBanner: false,
            navigatorObservers: [
              FirebaseAnalyticsObserver(
                analytics: FirebaseAnalytics.instance,
              ),
            ],
            themeMode: themeModeState,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: FutureBuilder<bool>(
              future: isUpdateRequired,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }

                if (snapshot.hasData && (snapshot.data ?? false)) {
                  return const ForceUpdatePage();
                }

                return seenOnboarding
                    ? const MainWrapperPage()
                    : const OnboardingPage();
              },
            ),
          ),
        );
      },
    );
  }
}
