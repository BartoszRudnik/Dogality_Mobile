import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/explore/presentation/cubit/explore_cubit.dart';
import 'package:dogality/features/explore/presentation/screen/explore_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ExploreCubit>(
      create: (context) => sl<ExploreCubit>(),
      child: const ExploreScreen(),
    );
  }
}
