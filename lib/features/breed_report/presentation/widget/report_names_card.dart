import 'package:dogality/features/breed_report/domain/entities/breed_report.dart';
import 'package:flutter/material.dart';

class ReportNamesCard extends StatelessWidget {
  const ReportNamesCard({required this.report, super.key});

  final BreedReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              const Icon(Icons.pets, size: 20, color: Colors.pinkAccent),
              const SizedBox(width: 8),
              Text(
                'Perfect Names',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.pinkAccent,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 50,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: report.suggestedNames.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final name = report.suggestedNames[index];
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF2A1A2E)
                      : const Color(0xFFFFF0F5),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Colors.pinkAccent.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.pinkAccent,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
