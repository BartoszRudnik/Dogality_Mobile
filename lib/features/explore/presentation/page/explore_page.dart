import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/screen/explore_screen.dart';
import 'package:dogality/features/quiz/domain/repositories/breeds_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ExploreCubit(repository: context.read<BreedsRepository>()),
      child: const ExploreScreen(),
    );
  }
}
