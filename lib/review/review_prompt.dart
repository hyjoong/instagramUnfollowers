import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// OS boundary so the request rules can be tested without the review sheet.
abstract interface class ReviewBackend {
  Future<bool> isAvailable();
  Future<void> requestReview();
}

class InAppReviewBackend implements ReviewBackend {
  @override
  Future<bool> isAvailable() => InAppReview.instance.isAvailable();

  @override
  Future<void> requestReview() => InAppReview.instance.requestReview();
}

/// Asks for a store review in every language (store ratings outside Korea are
/// still zero). The OS sheet is shown in the device language.
///
/// - From the second successful analysis, when the result has been seen. The
///   first one is left to the recheck reminder prompt.
/// - The caller skips the interstitial on the analysis that asks, so the two
///   never meet. Before 1.3.2 the review waited for an analysis without an ad,
///   which only came with a third analysis on the same day, so almost nobody
///   was asked.
/// - At most once every [interval].
class ReviewPromptController {
  ReviewPromptController({
    ReviewBackend? backend,
    Future<SharedPreferences> Function()? prefs,
    DateTime Function()? now,
  })  : _backend = backend ?? InAppReviewBackend(),
        _prefs = prefs ?? SharedPreferences.getInstance,
        _now = now ?? DateTime.now;

  static const completedKey = 'review_completed_analyses';
  static const lastRequestedKey = 'review_last_requested';
  static const interval = Duration(days: 90);

  final ReviewBackend _backend;
  final Future<SharedPreferences> Function() _prefs;
  final DateTime Function() _now;

  /// Records a successful analysis and returns whether a review should be
  /// asked for on it. Call it for every successful analysis, even ones that
  /// will not ask, so the count stays right.
  Future<bool> recordAnalysis() async {
    final prefs = await _prefs();
    final completed = (prefs.getInt(completedKey) ?? 0) + 1;
    await prefs.setInt(completedKey, completed);
    if (completed < 2) return false;

    final last = prefs.getInt(lastRequestedKey);
    if (last != null &&
        _now().difference(DateTime.fromMillisecondsSinceEpoch(last)) <
            interval) {
      return false;
    }
    // Checked here so an interstitial is not skipped for a sheet that cannot
    // be shown.
    try {
      return await _backend.isAvailable();
    } catch (error) {
      debugPrint('Review availability check failed: $error');
      return false;
    }
  }

  /// Asks the OS for the review sheet. Returns true when it was requested.
  /// The OS may still decide not to show it.
  Future<bool> request() async {
    try {
      await _backend.requestReview();
    } catch (error) {
      debugPrint('Review request failed: $error');
      return false;
    }
    final prefs = await _prefs();
    await prefs.setInt(lastRequestedKey, _now().millisecondsSinceEpoch);
    return true;
  }
}
