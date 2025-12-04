import 'package:hive_flutter/hive_flutter.dart';

class OfflineStorageService {
  static const String _userDataBox = 'user_data';
  static const String _matchesBox = 'matches';

  // Save user data locally
  static Future<void> saveUserData(
      String userId, Map<String, dynamic> userData) async {
    final box = await Hive.openBox(_userDataBox);
    await box.put(userId, userData);
  }

  // Get user data from local storage
  static Future<Map<String, dynamic>?> getUserData(String userId) async {
    final box = await Hive.openBox(_userDataBox);
    return box.get(userId);
  }

  // Save matches for offline viewing
  static Future<void> saveMatches(List<Map<String, dynamic>> matches) async {
    final box = await Hive.openBox(_matchesBox);
    await box.put('recent_matches', matches);
  }

  // Get offline matches
  static Future<List<Map<String, dynamic>>> getOfflineMatches() async {
    final box = await Hive.openBox(_matchesBox);
    final matches = box.get('recent_matches', defaultValue: []);
    return List<Map<String, dynamic>>.from(matches);
  }

  // Clear offline data
  static Future<void> clearOfflineData() async {
    await Hive.deleteBoxFromDisk(_userDataBox);
    await Hive.deleteBoxFromDisk(_matchesBox);
  }
}
