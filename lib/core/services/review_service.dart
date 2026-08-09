import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ReviewTrigger {
  topMatchSaved,
  reportViewed,
}

class ReviewService {
  static const String _kPositiveActionCountKey = 'review_positive_action_count';
  static const String _kLastReviewRequestAtKey = 'review_last_request_at';
  static const int _minPositiveActions = 3;
  static const Duration _requestCooldown = Duration(days: 120);

  final InAppReview _inAppReview = InAppReview.instance;

  Future<void> recordPositiveAction() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final currentCount = prefs.getInt(_kPositiveActionCountKey) ?? 0;
      await prefs.setInt(_kPositiveActionCountKey, currentCount + 1);
    } on Exception catch (_) {}
  }

  Future<void> requestReviewIfEligible(ReviewTrigger trigger) async {
    try {
      await recordPositiveAction();

      final prefs = await SharedPreferences.getInstance();
      final positiveActionCount = prefs.getInt(_kPositiveActionCountKey) ?? 0;
      final lastRequestMillis = prefs.getInt(_kLastReviewRequestAtKey);
      final isWithinCooldown =
          lastRequestMillis != null &&
          DateTime.now().difference(
                DateTime.fromMillisecondsSinceEpoch(lastRequestMillis),
              ) <
              _requestCooldown;

      if (positiveActionCount < _minPositiveActions || isWithinCooldown) {
        return;
      }

      if (await _inAppReview.isAvailable()) {
        await _inAppReview.requestReview();
        await prefs.setInt(
          _kLastReviewRequestAtKey,
          DateTime.now().millisecondsSinceEpoch,
        );
      }
    } on Exception catch (_) {
      // A review prompt must never interrupt the primary user journey.
    }
  }
}
