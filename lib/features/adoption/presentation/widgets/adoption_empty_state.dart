import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';

class AdoptionEmptyState extends StatelessWidget {
  const AdoptionEmptyState({this.onResetFilter, super.key});

  final VoidCallback? onResetFilter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              context.l10n.adoptionNoDogs,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.adoptionNoDogsDescription,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            if (onResetFilter != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onResetFilter,
                child: Text(context.l10n.adoptionClearFilters),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
