import 'package:flutter_test/flutter_test.dart';
import 'package:obrolin/core/extensions/string_extensions.dart';
import 'package:obrolin/core/utils/chat_id.dart';
import 'package:obrolin/core/utils/phone_utils.dart';
import 'package:obrolin/data/models/chat.dart';
import 'package:obrolin/data/models/enums.dart';
import 'package:obrolin/data/models/message.dart';

void main() {
  final time = DateTime(2026, 1, 2, 3, 4, 5);

  test('Message bolak-balik toMap/fromMap', () {
    final message = Message(
      id: 'c1',
      clientId: 'c1',
      chatId: 'a_b',
      senderId: 'a',
      type: MessageType.audio,
      mediaUrl: 'https://example.com/a.m4a',
      mediaMeta: const MediaMeta(
        duration: Duration(seconds: 3),
        waveform: [10, 50, 90],
      ),
      replyTo: const ReplyRef(messageId: 'm0', senderId: 'b', preview: 'hai'),
      createdAt: time,
    );

    final copy = Message.fromMap('c1', message.toMap());

    expect(copy.type, MessageType.audio);
    expect(copy.mediaMeta?.duration, const Duration(seconds: 3));
    expect(copy.mediaMeta?.waveform, [10, 50, 90]);
    expect(copy.replyTo?.preview, 'hai');
    expect(copy.createdAt, time);
    // "sending" tidak pernah ditulis ke server.
    expect(copy.status, MessageStatus.sent);
  });

  test('status centang dihitung dari semua penerima', () {
    final sent = Message(
      id: 'm',
      clientId: 'm',
      chatId: 'g',
      senderId: 'a',
      type: MessageType.text,
      status: MessageStatus.sent,
    );
    const members = ['a', 'b', 'c'];

    expect(sent.statusFor(members), MessageStatus.sent);
    expect(
      sent.copyWith(deliveredTo: ['b', 'c']).statusFor(members),
      MessageStatus.delivered,
    );
    expect(
      sent.copyWith(readBy: ['b']).statusFor(members),
      MessageStatus.sent,
    );
    expect(
      sent.copyWith(readBy: ['b', 'c']).statusFor(members),
      MessageStatus.read,
    );
  });

  test('Chat bolak-balik dan disembunyikan setelah dihapus', () {
    final chat = Chat(
      id: 'a_b',
      type: ChatType.direct,
      createdBy: 'a',
      memberIds: const ['a', 'b'],
      unreadCount: const {'b': 2},
      clearedAt: {'a': time},
      lastMessage: LastMessage(
        text: 'halo',
        senderId: 'a',
        type: MessageType.text,
        at: time,
      ),
    );

    final copy = Chat.fromMap(chat.id, chat.toMap());

    expect(copy.unreadFor('b'), 2);
    expect(copy.peerIdFor('a'), 'b');
    expect(copy.isHiddenFor('a'), isTrue);
    expect(copy.isHiddenFor('b'), isFalse);
  });

  test('directChatId tidak bergantung urutan', () {
    expect(directChatId('b', 'a'), 'a_b');
    expect(directChatId('a', 'b'), 'a_b');
  });

  test('toE164 membuang spasi, strip, dan nol di depan', () {
    expect(toE164('+62', '0812-3456 789'), '+628123456789');
    expect(toE164('+62', '+1 650 555 1234'), '+16505551234');
  });

  test('initials', () {
    expect('budi santoso wijaya'.initials, 'BS');
    expect('  '.initials, '');
  });
}
