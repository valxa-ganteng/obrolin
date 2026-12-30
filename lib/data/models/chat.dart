// chats/{chatId}
//
// Keputusan desain:
// - chatId direct = dua uid terurut digabung "_" (lihat core/utils/chat_id.dart)
//   supaya tidak mungkin ada chat ganda untuk pasangan yang sama.
// - lastMessage SELALU ada (saat chat dibuat: type system, teks kosong).
//   orderBy('lastMessage.at') membuang dokumen yang tidak punya field itu.
// - clearedAt (tambahan): "hapus chat" per user. Chat disembunyikan sampai ada
//   pesan baru, dan pesan sebelum waktu ini tidak ditampilkan.
// - title & photoUrl kosong untuk chat direct; diambil dari profil lawan bicara.

import 'enums.dart';
import 'model_parsing.dart';

class LastMessage {
  const LastMessage({
    required this.text,
    required this.senderId,
    required this.type,
    this.at,
  });

  factory LastMessage.fromMap(Map<String, Object?>? map) => LastMessage(
    text: stringFrom(map?['text']),
    senderId: stringFrom(map?['senderId']),
    type: enumFrom(MessageType.values, map?['type'], MessageType.system),
    at: dateFrom(map?['at']),
  );

  final String text;
  final String senderId;
  final MessageType type;
  final DateTime? at;

  Map<String, Object?> toMap() => {
    'text': text,
    'senderId': senderId,
    'type': type.name,
    'at': timestampFrom(at),
  };
}

class Chat {
  const Chat({
    required this.id,
    required this.type,
    required this.createdBy,
    required this.lastMessage,
    required this.memberIds,
    this.title,
    this.photoUrl,
    this.createdAt,
    this.pinnedBy = const [],
    this.mutedBy = const [],
    this.archivedBy = const [],
    this.adminIds = const [],
    this.unreadCount = const {},
    this.clearedAt = const {},
  });

  factory Chat.fromMap(String id, Map<String, Object?> map) {
    final unread = mapOrNull(map['unreadCount']) ?? const {};
    final cleared = mapOrNull(map['clearedAt']) ?? const {};
    return Chat(
      id: id,
      type: enumFrom(ChatType.values, map['type'], ChatType.direct),
      title: stringOrNull(map['title']),
      photoUrl: stringOrNull(map['photoUrl']),
      createdBy: stringFrom(map['createdBy']),
      createdAt: dateFrom(map['createdAt']),
      lastMessage: LastMessage.fromMap(mapOrNull(map['lastMessage'])),
      pinnedBy: stringListFrom(map['pinnedBy']),
      mutedBy: stringListFrom(map['mutedBy']),
      archivedBy: stringListFrom(map['archivedBy']),
      memberIds: stringListFrom(map['memberIds']),
      adminIds: stringListFrom(map['adminIds']),
      unreadCount: {
        for (final entry in unread.entries)
          entry.key: intOrNull(entry.value) ?? 0,
      },
      clearedAt: {
        for (final entry in cleared.entries)
          // Null = serverTimestamp masih pending; anggap "baru saja".
          entry.key: dateFrom(entry.value) ?? DateTime.now(),
      },
    );
  }

  final String id;
  final ChatType type;
  final String? title;
  final String? photoUrl;
  final String createdBy;
  final DateTime? createdAt;
  final LastMessage lastMessage;
  final List<String> pinnedBy;
  final List<String> mutedBy;
  final List<String> archivedBy;
  final List<String> memberIds;
  final List<String> adminIds;
  final Map<String, int> unreadCount;
  final Map<String, DateTime> clearedAt;

  bool get isGroup => type == ChatType.group;

  bool isPinnedFor(String uid) => pinnedBy.contains(uid);

  bool isMutedFor(String uid) => mutedBy.contains(uid);

  bool isArchivedFor(String uid) => archivedBy.contains(uid);

  bool isAdmin(String uid) => adminIds.contains(uid);

  int unreadFor(String uid) => unreadCount[uid] ?? 0;

  bool isHiddenFor(String uid) {
    final cleared = clearedAt[uid];
    final lastAt = lastMessage.at;
    return cleared != null && lastAt != null && !lastAt.isAfter(cleared);
  }

  /// Uid lawan bicara pada chat direct; null untuk grup.
  String? peerIdFor(String uid) {
    if (isGroup) {
      return null;
    }
    for (final memberId in memberIds) {
      if (memberId != uid) {
        return memberId;
      }
    }
    return null;
  }

  Map<String, Object?> toMap() => {
    'type': type.name,
    'title': title,
    'photoUrl': photoUrl,
    'createdBy': createdBy,
    'createdAt': timestampFrom(createdAt),
    'lastMessage': lastMessage.toMap(),
    'pinnedBy': pinnedBy,
    'mutedBy': mutedBy,
    'archivedBy': archivedBy,
    'memberIds': memberIds,
    'adminIds': adminIds,
    'unreadCount': unreadCount,
    'clearedAt': {
      for (final entry in clearedAt.entries)
        entry.key: timestampFrom(entry.value),
    },
  };

  Chat copyWith({
    String? title,
    String? Function()? photoUrl,
    LastMessage? lastMessage,
    List<String>? pinnedBy,
    List<String>? mutedBy,
    List<String>? archivedBy,
    List<String>? memberIds,
    List<String>? adminIds,
    Map<String, int>? unreadCount,
    Map<String, DateTime>? clearedAt,
  }) => Chat(
    id: id,
    type: type,
    title: title ?? this.title,
    photoUrl: photoUrl == null ? this.photoUrl : photoUrl(),
    createdBy: createdBy,
    createdAt: createdAt,
    lastMessage: lastMessage ?? this.lastMessage,
    pinnedBy: pinnedBy ?? this.pinnedBy,
    mutedBy: mutedBy ?? this.mutedBy,
    archivedBy: archivedBy ?? this.archivedBy,
    memberIds: memberIds ?? this.memberIds,
    adminIds: adminIds ?? this.adminIds,
    unreadCount: unreadCount ?? this.unreadCount,
    clearedAt: clearedAt ?? this.clearedAt,
  );
}
