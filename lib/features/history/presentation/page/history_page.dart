import 'package:dogality/core/di/injection_container.dart';
import 'package:dogality/features/explore/presentation/cubit/comparison_cubit.dart';
import 'package:dogality/features/history/presentation/cubit/breeds_history_cubit.dart';
import 'package:dogality/features/history/presentation/cubit/reports_history_cubit.dart';
import 'package:dogality/features/history/presentation/screen/history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({required this.onItemTapped, super.key});

  final void Function(int index) onItemTapped;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return MultiBlocProvider(
      providers: [
        BlocProvider<BreedsHistoryCubit>(
          key: ValueKey('saved-breeds-$languageCode'),
          create: (context) => sl<BreedsHistoryCubit>(),
        ),
        BlocProvider<ReportsHistoryCubit>(
          create: (context) =>
              sl<ReportsHistoryCubit>()..loadReports().ignore(),
        ),
        BlocProvider<ComparisonCubit>(
          create: (context) => sl<ComparisonCubit>(),
        ),
      ],
      child: HistoryScreen(
        onItemTapped: onItemTapped,
      ),
    );
  }
}
