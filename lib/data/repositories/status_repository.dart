import '../models/status_story.dart';

abstract interface class StatusRepository {
  /// Status aktif milik [uid] dan [contactIds] (satu query per uid).
  /// Untuk kontak, query wajib memfilter expiresAt > sekarang (rules).
  Stream<List<StatusStory>> watchStatuses(String uid, List<String> contactIds);

  Future<void> publish(String uid, StatusItem item);

  Future<void> delete(String statusId);

  Future<void> markViewed(String statusId, String viewerId);

  Future<bool> hasViewed(String statusId, String viewerId);

  /// Hanya untuk pemilik status.
  Stream<List<StatusView>> watchViews(String statusId);
}
