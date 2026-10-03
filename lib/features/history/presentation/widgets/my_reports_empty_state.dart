import 'package:dogality/features/history/presentation/cubit/reports_history_cubit.dart';
import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyReportsEmptyState extends StatelessWidget {
  const MyReportsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Dogi(
              mood: DogiMood.sleeping,
              screen: 'report_history',
              contextName: 'reports_empty',
              size: 140,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.historyNoReports,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () async {
                await context.read<ReportsHistoryCubit>().loadReports();
              },
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.historyRefresh),
            ),
          ],
        ),
      ),
    );
  }
}
