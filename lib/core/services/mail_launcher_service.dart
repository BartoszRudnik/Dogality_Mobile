import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MailLauncherService {
  Future<void> sendFeedback(BuildContext context) async {
    final emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'support@dogality.com',
      query: _encodeQueryParameters(<String, String>{
        'subject': 'Feedback - Dogality App',
      }),
    );

    try {
      if (!await launchUrl(emailLaunchUri)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open email app.')),
          );
        }
      }
    } on Exception catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open email app.')),
        );
      }
    }
  }

  String _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (MapEntry<String, String> e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }
}
