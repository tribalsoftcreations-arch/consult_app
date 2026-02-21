import 'package:firebase_messaging/firebase_messaging.dart';

class UserPreferencesService {
  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;

  static Future<void> subscribeToCategory(String category) async {
    await _messaging.subscribeToTopic(category.toLowerCase());
  }

  static Future<void> unsubscribeFromCategory(String category) async {
    await _messaging.unsubscribeFromTopic(category.toLowerCase());
  }
}
