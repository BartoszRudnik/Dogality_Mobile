import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class MailLauncherService {
  Future<void> sendFeedback(BuildContext context) async {
    final emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'dogality.app@gmail.com',
      query: _encodeQueryParameters(<String, String>{
        'subject': context.l10n.mailFeedbackSubject,
      }),
    );

    try {
      if (!await launchUrl(emailLaunchUri)) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.mailCouldNotOpen)),
          );
        }
      }
    } on Exception catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.mailCouldNotOpen)),
        );
      }
    }
  }

  String _encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map(
          (e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}',
        )
        .join('&');
  }
}
