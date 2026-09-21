import 'package:dogality/l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Maps backend and transport failures to safe, localized copy. Function
/// messages remain diagnostic only and must never be presented verbatim.
String localizedFamilyQuizError(BuildContext context, String rawError) {
  final error = rawError.toLowerCase();

  if (error.contains('removed from this family session')) {
    return context.l10n.familyQuizParticipantRemoved;
  }
  if (error.contains('not-found') || error.contains('session not found')) {
    return context.l10n.familyQuizSessionNotFound;
  }
  if (error.contains('deadline-exceeded') || error.contains('expired')) {
    return context.l10n.familyQuizSessionExpired;
  }
  if (error.contains('failed-precondition') ||
      error.contains('already started') ||
      error.contains('cannot be joined')) {
    return context.l10n.familyQuizJoiningClosed;
  }
  if (error.contains('already-exists') || error.contains('already in this')) {
    return context.l10n.familyQuizAlreadyJoined;
  }
  if (error.contains('permission-denied') ||
      error.contains('unauthenticated')) {
    return context.l10n.familyQuizAccessDenied;
  }
  return context.l10n.familyQuizCouldNotSave;
}
