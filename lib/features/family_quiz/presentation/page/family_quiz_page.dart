import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/family_quiz/presentation/cubit/family_quiz_session_cubit.dart';
import 'package:dogality/features/family_quiz/presentation/screens/family_quiz_entry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FamilyQuizPage extends StatelessWidget {
  const FamilyQuizPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<FamilyQuizSessionCubit>(
      create: (_) => sl<FamilyQuizSessionCubit>(),
      child: const FamilyQuizEntryScreen(),
    );
  }
}
