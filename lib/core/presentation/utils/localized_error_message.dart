import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Backend messages are diagnostics, not product copy. Keep them out of the
/// interface and resolve every known transport/state category locally.
String localizedErrorMessage(BuildContext context, String rawError) {
  final error = rawError.toLowerCase();

  if (error.contains('no internet') ||
      error.contains('network') ||
      error.contains('unavailable') ||
      error.contains('timeout')) {
    return context.l10n.errorNetwork;
  }
  if (error.contains('preparing') ||
      error.contains('in progress') ||
      error.contains('aborted') ||
      error.contains('reservation')) {
    return context.l10n.errorContentPreparing;
  }
  if (error.contains('unauthenticated') || error.contains('logged in')) {
    return context.l10n.errorSignInRequired;
  }
  if (error.contains('generation') ||
      error.contains('ai ') ||
      error.contains('could not unlock')) {
    return context.l10n.errorContentGeneration;
  }
  return context.l10n.errorGeneric;
}
