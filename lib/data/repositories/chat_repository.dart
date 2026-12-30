import '../models/chat.dart';

abstract interface class ChatRepository {
  /// Urut lastMessage.at terbaru. Pin/arsip/sembunyi difilter di provider.
  Stream<List<Chat>> watchChats(String uid);

  Stream<Chat?> watchChat(String chatId);

  Future<String> getOrCreateDirectChat({
    required String uid,
    required String peerUid,
  });

  Future<String> createGroup({
    required String creatorId,
    required String title,
    required List<String> memberIds,
    String? photoUrl,
  });

  Future<void> setPinned(String chatId, String uid, {required bool pinned});

  Future<void> setMuted(String chatId, String uid, {required bool muted});

  Future<void> setArchived(String chatId, String uid, {required bool archived});

  /// "Hapus chat" hanya untuk [uid] (mengisi clearedAt).
  Future<void> clearForUser(String chatId, String uid);

  /// Nolkan unreadCount milik [uid].
  Future<void> resetUnread(String chatId, String uid);

  Future<void> addMembers(String chatId, List<String> memberIds);

  Future<void> setAdmin(String chatId, String uid, {required bool isAdmin});

  /// Admin terakhir harus menunjuk admin lain dulu sebelum keluar.
  Future<void> leaveGroup(String chatId, String uid);
}
