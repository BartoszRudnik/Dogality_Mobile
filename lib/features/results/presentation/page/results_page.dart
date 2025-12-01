import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/results/presentation/cubit/results_cubit.dart';
import 'package:dogality/features/results/presentation/screen/results_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key, required this.userAnswers});

  final Map<String, Object> userAnswers;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ResultsCubit>(
      create: (context) =>
          sl<ResultsCubit>()..calculateResults(userAnswers),
      child: ResultsScreen(),
    );
  }
}
