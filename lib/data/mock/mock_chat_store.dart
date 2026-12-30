// Repository mock di memori untuk Tahap 3; diganti Firebase di Tahap 4.

import 'dart:async';

import '../../core/utils/chat_id.dart';
import '../../core/utils/client_id.dart';
import '../models/chat.dart';
import '../models/enums.dart';
import '../models/message.dart';
import '../repositories/chat_repository.dart';
import '../repositories/message_repository.dart';

const mockUid = 'me';

class MockChatStore implements ChatRepository, MessageRepository {
  MockChatStore() {
    _seed('c1', 'Rina Kartika', ['Sudah sampai?', 'Sebentar lagi'], unread: 2);
    _seed('c2', 'Tim Proyek', ['Rapat jam 10 ya'], group: true, pinned: true);
    _seed('c3', 'Andi Pratama', ['Makasih banyak'], muted: true);
  }

  final _changes = StreamController<void>.broadcast();
  final _chats = <String, Chat>{};
  final _messages = <Message>[];

  void _seed(
    String id,
    String title,
    List<String> texts, {
    int unread = 0,
    bool group = false,
    bool pinned = false,
    bool muted = false,
  }) {
    final start = DateTime.now().subtract(Duration(hours: _chats.length * 20));
    for (var i = 0; i < texts.length; i++) {
      _messages.add(
        Message(
          id: '$id-$i',
          clientId: '$id-$i',
          chatId: id,
          senderId: id,
          type: MessageType.text,
          text: texts[i],
          status: MessageStatus.read,
          createdAt: start.add(Duration(minutes: i)),
        ),
      );
    }
    _chats[id] = Chat(
      id: id,
      type: group ? ChatType.group : ChatType.direct,
      // Mock mengisi title juga untuk direct agar tidak perlu repo profil.
      title: title,
      createdBy: mockUid,
      memberIds: [mockUid, id],
      adminIds: group ? [mockUid] : const [],
      pinnedBy: pinned ? [mockUid] : const [],
      mutedBy: muted ? [mockUid] : const [],
      unreadCount: {mockUid: unread},
      lastMessage: LastMessage(
        text: texts.last,
        senderId: id,
        type: MessageType.text,
        at: start.add(Duration(minutes: texts.length - 1)),
      ),
    );
  }

  Stream<T> _watch<T>(T Function() read) => Stream.multi((controller) {
    controller.add(read());
    final subscription = _changes.stream.listen((_) => controller.add(read()));
    controller.onCancel = subscription.cancel;
  });

  Future<void> _update(String id, Chat Function(Chat) change) async {
    final chat = _chats[id];
    if (chat != null) {
      _chats[id] = change(chat);
      _changes.add(null);
    }
  }

  List<String> _toggle(List<String> list, String uid, bool on) => [
    ...list.where((item) => item != uid),
    if (on) uid,
  ];

  Future<void> setTitle(String chatId, String title) =>
      _update(chatId, (c) => c.copyWith(title: title));

  @override
  Stream<List<Chat>> watchChats(String uid) => _watch(
    () =>
        _chats.values.where((c) => c.memberIds.contains(uid)).toList()..sort(
          (a, b) => (b.lastMessage.at ?? DateTime(0)).compareTo(
            a.lastMessage.at ?? DateTime(0),
          ),
        ),
  );

  @override
  Stream<Chat?> watchChat(String chatId) => _watch(() => _chats[chatId]);

  @override
  Future<String> getOrCreateDirectChat({
    required String uid,
    required String peerUid,
  }) async {
    final id = directChatId(uid, peerUid);
    _chats.putIfAbsent(
      id,
      () => Chat(
        id: id,
        type: ChatType.direct,
        createdBy: uid,
        memberIds: [uid, peerUid],
        lastMessage: LastMessage(
          text: '',
          senderId: uid,
          type: MessageType.system,
          at: DateTime.now(),
        ),
      ),
    );
    _changes.add(null);
    return id;
  }

  @override
  Future<String> createGroup({
    required String creatorId,
    required String title,
    required List<String> memberIds,
    String? photoUrl,
  }) async {
    final id = newClientId();
    _chats[id] = Chat(
      id: id,
      type: ChatType.group,
      title: title,
      photoUrl: photoUrl,
      createdBy: creatorId,
      memberIds: {creatorId, ...memberIds}.toList(),
      adminIds: [creatorId],
      lastMessage: LastMessage(
        text: '',
        senderId: creatorId,
        type: MessageType.system,
        at: DateTime.now(),
      ),
    );
    _changes.add(null);
    return id;
  }

  @override
  Future<void> setPinned(String chatId, String uid, {required bool pinned}) =>
      _update(
        chatId,
        (c) => c.copyWith(pinnedBy: _toggle(c.pinnedBy, uid, pinned)),
      );

  @override
  Future<void> setMuted(String chatId, String uid, {required bool muted}) =>
      _update(
        chatId,
        (c) => c.copyWith(mutedBy: _toggle(c.mutedBy, uid, muted)),
      );

  @override
  Future<void> setArchived(
    String chatId,
    String uid, {
    required bool archived,
  }) => _update(
    chatId,
    (c) => c.copyWith(archivedBy: _toggle(c.archivedBy, uid, archived)),
  );

  @override
  Future<void> clearForUser(String chatId, String uid) => _update(
    chatId,
    (c) => c.copyWith(clearedAt: {...c.clearedAt, uid: DateTime.now()}),
  );

  @override
  Future<void> resetUnread(String chatId, String uid) => _update(
    chatId,
    (c) => c.copyWith(unreadCount: {...c.unreadCount, uid: 0}),
  );

  @override
  Future<void> addMembers(String chatId, List<String> memberIds) => _update(
    chatId,
    (c) => c.copyWith(memberIds: {...c.memberIds, ...memberIds}.toList()),
  );

  @override
  Future<void> setAdmin(String chatId, String uid, {required bool isAdmin}) =>
      _update(
        chatId,
        (c) => c.copyWith(adminIds: _toggle(c.adminIds, uid, isAdmin)),
      );

  @override
  Future<void> leaveGroup(String chatId, String uid) => _update(chatId, (c) {
    final admins = _toggle(c.adminIds, uid, false);
    final members = _toggle(c.memberIds, uid, false);
    if (admins.isEmpty && members.isNotEmpty) {
      throw StateError('last-admin');
    }
    return c.copyWith(memberIds: members, adminIds: admins);
  });

  List<Message> _of(String chatId) =>
      _messages.where((m) => m.chatId == chatId).toList().reversed.toList();

  @override
  Stream<List<Message>> watchMessages(String chatId, {required int limit}) =>
      _watch(() => _of(chatId).take(limit).toList());

  @override
  Future<void> send(Message draft) async {
    if (_messages.any((m) => m.id == draft.id)) {
      return;
    }
    final now = DateTime.now();
    _messages.add(
      draft.copyWith(status: MessageStatus.sent, createdAt: now),
    );
    await _update(
      draft.chatId,
      (c) => c.copyWith(
        lastMessage: LastMessage(
          text: draft.text,
          senderId: draft.senderId,
          type: draft.type,
          at: now,
        ),
      ),
    );
  }

  void _edit(String id, Message Function(Message) change) {
    final index = _messages.indexWhere((m) => m.id == id);
    if (index >= 0) {
      _messages[index] = change(_messages[index]);
      _changes.add(null);
    }
  }

  @override
  Future<void> edit(String messageId, String text) async => _edit(
    messageId,
    (m) => m.copyWith(text: text, editedAt: DateTime.now()),
  );

  @override
  Future<void> deleteForMe(String messageId, String uid) async => _edit(
    messageId,
    (m) => m.copyWith(deletedFor: _toggle(m.deletedFor, uid, true)),
  );

  @override
  Future<void> markDelivered(List<String> messageIds, String uid) async {
    for (final id in messageIds) {
      _edit(
        id,
        (m) => m.copyWith(deliveredTo: _toggle(m.deliveredTo, uid, true)),
      );
    }
  }

  @override
  Future<void> markRead(List<String> messageIds, String uid) async {
    for (final id in messageIds) {
      _edit(id, (m) => m.copyWith(readBy: _toggle(m.readBy, uid, true)));
    }
  }

  @override
  Future<List<Message>> search(String chatId, String query) async => _of(chatId)
      .where((m) => m.text.toLowerCase().contains(query.toLowerCase()))
      .toList();

  @override
  Future<List<Message>> fetchMedia(
    String chatId, {
    required Set<MessageType> types,
  }) async => _of(chatId).where((m) => types.contains(m.type)).toList();

  @override
  Stream<Set<String>> watchTyping(String chatId) =>
      _watch(() => chatId == 'c2' ? {'c2'} : <String>{});

  // Mock hanya punya satu pengguna aktif.
  @override
  Future<void> setTyping(
    String chatId,
    String uid, {
    required bool isTyping,
  }) async {}
}
