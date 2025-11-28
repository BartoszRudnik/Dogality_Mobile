import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source_impl.dart';
import 'package:dogality/features/quiz/data/repositories/breeds_repository_impl.dart';
import 'package:dogality/features/results/domain/services/matching_engine.dart';
import 'package:dogality/features/results/domain/usecases/calculate_match_usecase.dart';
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
      create: (context) => ResultsCubit(
        calculateMatchUseCase: CalculateMatchUseCase(
          breedsRepository: BreedsRepositoryImpl(
            dataSource: BreedsLocalDataSourceImpl(),
          ),
          matchingEngine: MatchingEngine(),
        ),
      )..calculateResults(userAnswers),
      child: ResultsScreen(),
    );
  }
}
