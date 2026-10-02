import 'package:dogality/features/mascot/domain/dogi_mood.dart';
import 'package:dogality/features/mascot/presentation/widgets/dogi.dart';
import 'package:flutter/material.dart';

/// One compact appearance per view; real dog photographs keep visual priority.
class DogiMessage extends StatelessWidget {
  const DogiMessage({
    required this.message,
    required this.mood,
    required this.screen,
    required this.contextName,
    this.title,
    this.onTap,
    this.actionLabel,
    super.key,
  });

  final String message;
  final String? title;
  final DogiMood mood;
  final String screen;
  final String contextName;
  final VoidCallback? onTap;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Dogi(mood: mood, screen: screen, contextName: contextName, size: 64),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (title != null) ...[
                Text(title!, style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 4),
              ],
              Text(message, style: Theme.of(context).textTheme.bodyMedium),
              if (onTap != null && actionLabel != null)
                TextButton(onPressed: onTap, child: Text(actionLabel!)),
            ],
          ),
        ),
      ],
    ),
  );
}
