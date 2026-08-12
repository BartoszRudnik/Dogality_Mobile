import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/breed_details/presentation/cubit/breed_details_cubit.dart';
import 'package:dogality/features/breed_details/presentation/screen/breed_details_screen.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BreedDetailsPage extends StatelessWidget {
  const BreedDetailsPage({
    required this.breed,
    required this.matchPercentage,
    this.heroTag,
    this.analyticsSource = 'breed_details',
    super.key,
  });

  final Breed breed;
  final int matchPercentage;
  final String? heroTag;
  final String analyticsSource;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BreedDetailsCubit>(
      create: (context) => sl<BreedDetailsCubit>(
        param1: breed,
        param2: matchPercentage,
      ),
      child: BreedDetailsScreen(
        heroTag: heroTag,
        breed: breed,
        matchPercentage: matchPercentage,
        analyticsSource: analyticsSource,
      ),
    );
  }
}
