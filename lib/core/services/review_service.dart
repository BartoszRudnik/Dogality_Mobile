import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReviewService {
  static const String _kReviewCountKey = 'review_trigger_count';
  static const int _kTriggerCount = 3;

  final InAppReview _inAppReview = InAppReview.instance;

  Future<void> logPositiveAction() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      var currentCount = prefs.getInt(_kReviewCountKey) ?? 0;

      currentCount++;
      await prefs.setInt(_kReviewCountKey, currentCount);

      if (currentCount == _kTriggerCount) {
        await _requestReview();
      }
    } on Exception catch (_) {}
  }

  Future<void> _requestReview() async {
    if (await _inAppReview.isAvailable()) {
      await _inAppReview.requestReview();
    }
  }
}
