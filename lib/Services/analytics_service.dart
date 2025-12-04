import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // Log user registration
  static Future<void> logRegistration(String userId, String gender) async {
    await _analytics.logSignUp(signUpMethod: 'email');
    await _analytics.logEvent(
      name: 'user_registration',
      parameters: {
        'user_id': userId,
        'gender': gender,
        'timestamp': DateTime.now().toString(),
      },
    );
  }

  // Log login
  static Future<void> logLogin(String userId) async {
    await _analytics.logLogin(loginMethod: 'firebase');
    await _analytics.logEvent(
      name: 'user_login',
      parameters: {
        'user_id': userId,
        'timestamp': DateTime.now().toString(),
      },
    );
  }

  // Log profile view
  static Future<void> logProfileView(String profileId, String gender) async {
    await _analytics.logEvent(
      name: 'profile_viewed',
      parameters: {
        'profile_id': profileId,
        'gender': gender,
        'timestamp': DateTime.now().toString(),
      },
    );
  }

  // Log match action
  static Future<void> logMatchAction(String action, String matchId) async {
    await _analytics.logEvent(
      name: 'match_action',
      parameters: {
        'action': action, // 'like', 'dislike', 'message'
        'match_id': matchId,
        'timestamp': DateTime.now().toString(),
      },
    );
  }

  // Log feature usage
  static Future<void> logFeatureUsage(String featureName) async {
    await _analytics.logEvent(
      name: 'feature_used',
      parameters: {
        'feature': featureName,
        'timestamp': DateTime.now().toString(),
      },
    );
  }
}
