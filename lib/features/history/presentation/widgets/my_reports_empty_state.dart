import 'package:dogality/features/history/presentation/cubit/reports_history_cubit.dart';
import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyReportsEmptyState extends StatelessWidget {
  const MyReportsEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            context.l10n.historyNoReports,
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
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
    );
  }
}
