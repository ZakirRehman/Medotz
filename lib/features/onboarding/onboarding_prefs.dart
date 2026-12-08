import 'package:medots/core/error/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String kHasSeenOnboardingKey = 'has_seen_onboarding';

/// Returns whether the caregiver has already completed the onboarding flow.
Future<bool> hasSeenOnboarding() async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(kHasSeenOnboardingKey) ?? false;
  } catch (error, stackTrace) {
    AppLogger.recordError(
      error,
      stackTrace,
      context: 'read_onboarding_pref',
    );
    return false;
  }
}

/// Persists locally that the caregiver has completed or skipped onboarding.
Future<void> markOnboardingSeen() async {
  try {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kHasSeenOnboardingKey, true);
  } catch (error, stackTrace) {
    AppLogger.recordError(
      error,
      stackTrace,
      context: 'write_onboarding_pref',
    );
  }
}
