import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:dogality/features/breed_report/presentation/widget/report_stat_tile.dart';
import 'package:flutter/material.dart';

class ReportGridStats extends StatelessWidget {
  const ReportGridStats({
    required this.report,
    required this.goldColor,
    super.key,
  });

  final BreedReport report;
  final Color goldColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: ReportStatTile(
            label: 'Monthly Cost',
            value: '\$${report.monthlyCostUsd}',
            icon: Icons.attach_money,
            color: Colors.green,
            isDark: isDark,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ReportStatTile(
            label: 'Best For',
            value: report.bestFor,
            icon: Icons.home,
            color: goldColor,
            isDark: isDark,
          ),
        ),
      ],
    );
  }
}
