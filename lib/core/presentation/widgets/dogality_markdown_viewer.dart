import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';

class DogalityMarkdownViewer extends StatelessWidget {
  const DogalityMarkdownViewer({
    required this.content,
    super.key,
    this.padding = EdgeInsets.zero,
    this.selectable = true,
  });

  final String content;
  final EdgeInsetsGeometry padding;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return Padding(
      padding: padding,
      child: MarkdownBody(
        data: content,
        selectable: selectable,
        styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
          h1: theme.textTheme.headlineSmall?.copyWith(
            color: primaryColor,
            fontWeight: FontWeight.bold,
            height: 1.5,
          ),
          h2: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.textTheme.titleLarge?.color,
          ),
          p: theme.textTheme.bodyMedium?.copyWith(
            height: 1.6,
            fontSize: 16,
          ),
          listBullet: TextStyle(
            color: primaryColor,
            fontSize: 16,
          ),
          strong: const TextStyle(fontWeight: FontWeight.w700),
        ),
        onTapLink: (text, href, title) async {
          if (href != null) {
            await launchUrl(Uri.parse(href));
          }
        },
      ),
    );
  }
}
