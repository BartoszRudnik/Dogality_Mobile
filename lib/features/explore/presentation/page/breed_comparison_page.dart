import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/explore/presentation/cubit/comparison_cubit.dart';
import 'package:dogality/features/explore/presentation/screen/breed_comparison_screen.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BreedComparisonPage extends StatelessWidget {
  const BreedComparisonPage({
    required this.breedA,
    required this.breedB,
    this.analyticsSource = 'comparison_explore',
    super.key,
  });

  final Breed breedA;
  final Breed breedB;
  final String analyticsSource;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ComparisonCubit>(
      create: (context) => sl<ComparisonCubit>()
        ..checkAvailability(
          breedA.name,
          breedB.name,
          breed1Id: breedA.id,
          breed2Id: breedB.id,
        ).ignore(),
      child: BreedComparisonScreen(
        breedA: breedA,
        breedB: breedB,
        analyticsSource: analyticsSource,
      ),
    );
  }
}
