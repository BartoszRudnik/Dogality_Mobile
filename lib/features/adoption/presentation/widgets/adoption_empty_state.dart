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
            const Text(
              'No dogs found',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "We didn't find any dogs matching your criteria.\nTry changing the filters.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            if (onResetFilter != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onResetFilter,
                child: const Text('Clear filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
