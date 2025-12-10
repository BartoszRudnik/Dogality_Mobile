import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/history/presentation/cubit/history_cubit.dart';
import 'package:dogality/features/quiz/presentation/cubit/quiz_cubit.dart';
import 'package:dogality/features/settings/presentation/screen/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<HistoryCubit>(
          create: (context) => sl<HistoryCubit>(),
        ),
        BlocProvider<QuizCubit>(
          create: (context) => sl<QuizCubit>(),
        ),
      ],
      child: const SettingsScreen(),
    );
  }
}
