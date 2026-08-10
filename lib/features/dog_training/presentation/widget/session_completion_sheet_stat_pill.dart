import 'package:flutter/material.dart';

class SessionCompletionSheetStatPill extends StatelessWidget {
  const SessionCompletionSheetStatPill({
    required this.icon,
    required this.label,
    super.key,
    this.highlight = false,
  });

  final String icon;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: highlight
            ? const Color(0xFF00B4AB).withValues(alpha: 0.1)
            : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            icon,
            style: const TextStyle(fontSize: 20),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: highlight ? const Color(0xFF00B4AB) : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
