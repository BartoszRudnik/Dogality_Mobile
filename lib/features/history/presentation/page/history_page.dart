import 'package:dogality/features/history/domain/repositories/history_repository.dart';
import 'package:dogality/features/history/presentation/cubit/history_cubit.dart';
import 'package:dogality/features/history/presentation/screen/history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<HistoryCubit>(
      create: (context) =>
          HistoryCubit(repository: context.read<HistoryRepository>()),
      child: HistoryScreen(),
    );
  }
}
