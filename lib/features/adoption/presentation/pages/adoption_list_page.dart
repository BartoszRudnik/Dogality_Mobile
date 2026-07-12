import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/adoption/domain/entities/adoption_filter.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_filter_cubit.dart';
import 'package:dogality/features/adoption/presentation/cubit/adoption_list_cubit.dart';
import 'package:dogality/features/adoption/presentation/screens/adoption_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AdoptionListPage extends StatelessWidget {
  const AdoptionListPage({
    this.initialFilter,
    super.key,
  });

  final AdoptionFilter? initialFilter;

  @override
  Widget build(BuildContext context) {
    final filter = initialFilter ?? const AdoptionFilter.empty();

    return MultiBlocProvider(
      providers: [
        BlocProvider<AdoptionFilterCubit>(
          create: (_) => sl<AdoptionFilterCubit>()..updateFilter(filter),
        ),
        BlocProvider<AdoptionListCubit>(
          create: (_) => sl<AdoptionListCubit>()..load(filter).ignore(),
        ),
      ],
      child: AdoptionListScreen(
        initialFilter: filter,
      ),
    );
  }
}
