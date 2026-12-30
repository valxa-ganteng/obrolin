// messages/{messageId}
//
// Keputusan desain:
// - messageId == clientId. Kirim ulang memakai id yang sama, jadi tidak
//   pernah menghasilkan pesan ganda.
// - mediaMeta.duration dalam milidetik.
// - mediaMeta.waveform (tambahan): amplitudo 0..100 untuk voice note.
// - mediaMeta.lat/lng (tambahan): tipe location butuh koordinat.
// - Centang (sent/delivered/read) dihitung dari deliveredTo & readBy.

import 'enums.dart';
import 'model_parsing.dart';

class MediaMeta {
  const MediaMeta({
    this.width,
    this.height,
    this.duration,
    this.size,
    this.mime,
    this.name,
    this.waveform = const [],
    this.latitude,
    this.longitude,
  });

  factory MediaMeta.fromMap(Map<String, Object?> map) {
    final durationMs = intOrNull(map['duration']);
    return MediaMeta(
      width: intOrNull(map['w']),
      height: intOrNull(map['h']),
      duration: durationMs == null ? null : Duration(milliseconds: durationMs),
      size: intOrNull(map['size']),
      mime: stringOrNull(map['mime']),
      name: stringOrNull(map['name']),
      waveform: intListFrom(map['waveform']),
      latitude: doubleOrNull(map['lat']),
      longitude: doubleOrNull(map['lng']),
    );
  }

  final int? width;
  final int? height;
  final Duration? duration;

  /// Ukuran berkas dalam byte.
  final int? size;
  final String? mime;
  final String? name;
  final List<int> waveform;
  final double? latitude;
  final double? longitude;

  Map<String, Object?> toMap() => {
    'w': width,
    'h': height,
    'duration': duration?.inMilliseconds,
    'size': size,
    'mime': mime,
    'name': name,
    'waveform': waveform,
    'lat': latitude,
    'lng': longitude,
  };
}

class ReplyRef {
  const ReplyRef({
    required this.messageId,
    required this.senderId,
    required this.preview,
  });

  factory ReplyRef.fromMap(Map<String, Object?> map) => ReplyRef(
    messageId: stringFrom(map['messageId']),
    senderId: stringFrom(map['senderId']),
    preview: stringFrom(map['preview']),
  );

  final String messageId;
  final String senderId;
  final String preview;

  Map<String, Object?> toMap() => {
    'messageId': messageId,
    'senderId': senderId,
    'preview': preview,
  };
}

class Message {
  const Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.type,
    required this.clientId,
    this.text = '',
    this.mediaUrl,
    this.mediaMeta,
    this.replyTo,
    this.status = MessageStatus.sending,
    this.readBy = const [],
    this.deliveredTo = const [],
    this.deletedFor = const [],
    this.editedAt,
    this.createdAt,
  });

  factory Message.fromMap(String id, Map<String, Object?> map) {
    final meta = mapOrNull(map['mediaMeta']);
    final reply = mapOrNull(map['replyTo']);
    return Message(
      id: id,
      chatId: stringFrom(map['chatId']),
      senderId: stringFrom(map['senderId']),
      type: enumFrom(MessageType.values, map['type'], MessageType.text),
      clientId: stringFrom(map['clientId'], id),
      text: stringFrom(map['text']),
      mediaUrl: stringOrNull(map['mediaUrl']),
      mediaMeta: meta == null ? null : MediaMeta.fromMap(meta),
      replyTo: reply == null ? null : ReplyRef.fromMap(reply),
      status: enumFrom(MessageStatus.values, map['status'], MessageStatus.sent),
      readBy: stringListFrom(map['readBy']),
      deliveredTo: stringListFrom(map['deliveredTo']),
      deletedFor: stringListFrom(map['deletedFor']),
      editedAt: dateFrom(map['editedAt']),
      createdAt: dateFrom(map['createdAt']),
    );
  }

  final String id;
  final String chatId;
  final String senderId;
  final MessageType type;
  final String clientId;
  final String text;
  final String? mediaUrl;
  final MediaMeta? mediaMeta;
  final ReplyRef? replyTo;
  final MessageStatus status;
  final List<String> readBy;
  final List<String> deliveredTo;
  final List<String> deletedFor;
  final DateTime? editedAt;

  /// Null selama serverTimestamp belum dikonfirmasi server.
  final DateTime? createdAt;

  bool get isEdited => editedAt != null;

  bool isDeletedFor(String uid) => deletedFor.contains(uid);

  /// Status centang untuk pengirim. [memberIds] = seluruh anggota chat.
  MessageStatus statusFor(Iterable<String> memberIds) {
    if (status == MessageStatus.sending) {
      return MessageStatus.sending;
    }
    final recipients = memberIds.where((id) => id != senderId).toList();
    if (recipients.isEmpty) {
      return MessageStatus.sent;
    }
    if (recipients.every(readBy.contains)) {
      return MessageStatus.read;
    }
    final delivered = recipients.every(
      (id) => deliveredTo.contains(id) || readBy.contains(id),
    );
    return delivered ? MessageStatus.delivered : MessageStatus.sent;
  }

  /// Bentuk yang ditulis ke server: `sending` disimpan sebagai `sent`.
  /// Repository Firebase wajib mengganti createdAt dengan serverTimestamp.
  Map<String, Object?> toMap() => {
    'chatId': chatId,
    'senderId': senderId,
    'type': type.name,
    'text': text,
    'mediaUrl': mediaUrl,
    'mediaMeta': mediaMeta?.toMap(),
    'replyTo': replyTo?.toMap(),
    'status':
        (status == MessageStatus.sending ? MessageStatus.sent : status).name,
    'readBy': readBy,
    'deliveredTo': deliveredTo,
    'deletedFor': deletedFor,
    'editedAt': timestampFrom(editedAt),
    'createdAt': timestampFrom(createdAt),
    'clientId': clientId,
  };

  Message copyWith({
    String? text,
    String? mediaUrl,
    MessageStatus? status,
    List<String>? readBy,
    List<String>? deliveredTo,
    List<String>? deletedFor,
    DateTime? editedAt,
    DateTime? createdAt,
  }) => Message(
    id: id,
    chatId: chatId,
    senderId: senderId,
    type: type,
    clientId: clientId,
    text: text ?? this.text,
    mediaUrl: mediaUrl ?? this.mediaUrl,
    mediaMeta: mediaMeta,
    replyTo: replyTo,
    status: status ?? this.status,
    readBy: readBy ?? this.readBy,
    deliveredTo: deliveredTo ?? this.deliveredTo,
    deletedFor: deletedFor ?? this.deletedFor,
    editedAt: editedAt ?? this.editedAt,
    createdAt: createdAt ?? this.createdAt,
  );
}
