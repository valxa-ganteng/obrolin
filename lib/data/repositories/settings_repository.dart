import '../models/notification_settings.dart';

abstract interface class SettingsRepository {
  Stream<NotificationSettings> watchNotifications(String uid);

  Future<void> saveNotifications(String uid, NotificationSettings settings);

  Future<int> cacheSizeBytes();

  Future<void> clearCache();
}
