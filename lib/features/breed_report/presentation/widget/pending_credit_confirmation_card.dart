import 'package:dogality/features/theme/presentation/constants/app_colors.dart';
import 'package:flutter/material.dart';

class PendingCreditConfirmationCard extends StatelessWidget {
  const PendingCreditConfirmationCard({
    required this.onRecheck,
    super.key,
  });

  final Future<void> Function() onRecheck;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.primary.withValues(alpha: 0.7)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.hourglass_top_rounded, color: AppColors.primary),
        const SizedBox(height: 12),
        const Text(
          'Your purchase is being confirmed',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Your pending purchase was saved. You can safely leave and come back — we will check again when you return.',
          style: TextStyle(color: Colors.white70, height: 1.35),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: onRecheck,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Check credit confirmation'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    ),
  );
}
