import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/home/presentation/page/home_page.dart';
import 'package:dogality/features/theme/presentation/cubit/theme_cubit.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DogalityApp extends StatelessWidget {
  const DogalityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ThemeCubit>(
      create: (context) => sl<ThemeCubit>(),
      child: DogalityAppContent(),
    );
  }
}

class DogalityAppContent extends StatelessWidget {
  const DogalityAppContent({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeModeState) {
        return GestureDetector(
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: MaterialApp(
            title: 'Dogality',
            debugShowCheckedModeBanner: false,
            navigatorObservers: [
              FirebaseAnalyticsObserver(
                analytics: FirebaseAnalytics.instance,
              ),
            ],
            themeMode: themeModeState,
            theme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.light,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF2EC4B6),
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: const Color(0xFFF8F9FA),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.white,
                elevation: 0,
                iconTheme: IconThemeData(color: Colors.black87),
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              brightness: Brightness.dark,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF2EC4B6),
                brightness: Brightness.dark,
                surface: const Color(0xFF121212),
              ),
              scaffoldBackgroundColor: const Color(0xFF000000),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF121212),
                elevation: 0,
              ),
            ),
            home: HomePage(),
          ),
        );
      },
    );
  }
}
