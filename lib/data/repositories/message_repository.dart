import '../models/enums.dart';
import '../models/message.dart';

abstract interface class MessageRepository {
  /// Terbaru dulu (cocok untuk ListView reverse).
  Stream<List<Message>> watchMessages(String chatId, {required int limit});

  /// Idempoten: id dokumen = clientId. Sekaligus memperbarui lastMessage dan
  /// unreadCount pada chat.
  Future<void> send(Message draft);

  Future<void> edit(String messageId, String text);

  Future<void> deleteForMe(String messageId, String uid);

  Future<void> markDelivered(List<String> messageIds, String uid);

  /// Dilewati kalau privacy.readReceipts milik [uid] mati.
  Future<void> markRead(List<String> messageIds, String uid);

  /// Firestore tidak punya full-text search: filter dilakukan di client.
  Future<List<Message>> search(String chatId, String query);

  Future<List<Message>> fetchMedia(
    String chatId, {
    required Set<MessageType> types,
  });

  /// chats/{chatId}/typing/{uid}: kumpulan uid yang sedang mengetik.
  Stream<Set<String>> watchTyping(String chatId);

  Future<void> setTyping(String chatId, String uid, {required bool isTyping});
}
