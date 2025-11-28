import 'package:dogality/features/breed_details/presentation/cubit/breed_details_cubit.dart';
import 'package:dogality/features/breed_details/presentation/screen/breed_details_screen.dart';
import 'package:dogality/features/history/data/local/db/app_database.dart';
import 'package:dogality/features/history/data/repositories/history_repository_impl.dart';
import 'package:dogality/features/quiz/data/datasources/breeds_local_data_source_impl.dart';
import 'package:dogality/features/quiz/data/repositories/breeds_repository_impl.dart';
import 'package:dogality/features/quiz/domain/entities/breed.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BreedDetailsPage extends StatelessWidget {
  const BreedDetailsPage({
    super.key,
    required this.breed,
    required this.matchPercentage,
  });

  final Breed breed;
  final int matchPercentage;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<BreedDetailsCubit>(
      create: (context) => BreedDetailsCubit(
        historyRepository: HistoryRepositoryImpl(
          db: AppDatabase(),
          breedsRepository: BreedsRepositoryImpl(
            dataSource: BreedsLocalDataSourceImpl(),
          ),
        ),
        breed: breed,
        matchPercentage: matchPercentage,
      ),
      child: BreedDetailsScreen(
        breed: breed,
        matchPercentage: matchPercentage,
      ),
    );
  }
}
