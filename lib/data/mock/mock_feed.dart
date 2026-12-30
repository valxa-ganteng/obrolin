// State mock status & panggilan; Tahap 4 diganti repository Firebase.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/client_id.dart';
import '../models/call_log.dart';
import '../models/enums.dart';
import '../models/status_story.dart';
import 'mock_chat_store.dart';

StatusStory _story(String uid, List<String> texts, int color) => StatusStory(
  id: newClientId(),
  uid: uid,
  createdAt: DateTime.now(),
  expiresAt: DateTime.now().add(const Duration(hours: 24)),
  items: [
    for (final text in texts)
      StatusItem(type: StatusItemType.text, text: text, bgColor: color),
  ],
);

class StatusNotifier extends Notifier<List<StatusStory>> {
  @override
  List<StatusStory> build() => [
    _story('c1', ['Lagi ngopi', 'Hujan lagi'], 0xFF00695C),
    _story('c4', ['Selamat pagi'], 0xFF6A1B9A),
  ];

  void publish(String text, int color) =>
      state = [...state, _story(mockUid, [text], color)];
}

final statusProvider = NotifierProvider<StatusNotifier, List<StatusStory>>(
  StatusNotifier.new,
);

class SeenNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void mark(String storyId) {
    if (!state.contains(storyId)) {
      state = {...state, storyId};
    }
  }
}

final seenProvider = NotifierProvider<SeenNotifier, Set<String>>(
  SeenNotifier.new,
);

class CallsNotifier extends Notifier<List<CallLog>> {
  @override
  List<CallLog> build() => [
    for (final (i, peer, out, type, result) in [
      (1, 'c1', true, CallType.video, CallState.ended),
      (2, 'c3', false, CallType.voice, CallState.missed),
      (3, 'c4', false, CallType.voice, CallState.ended),
    ])
      CallLog(
        id: 'call$i',
        chatId: peer,
        callerId: out ? mockUid : peer,
        calleeId: out ? peer : mockUid,
        type: type,
        state: result,
        startedAt: DateTime.now().subtract(Duration(hours: i * 7)),
      ),
  ];

  String start(String chatId, String peer, CallType type) {
    final call = CallLog(
      id: newClientId(),
      chatId: chatId,
      callerId: mockUid,
      calleeId: peer,
      type: type,
      state: CallState.ringing,
      startedAt: DateTime.now(),
    );
    state = [call, ...state];
    return call.id;
  }

  void finish(String id, int seconds) => state = [
    for (final call in state)
      call.id == id
          ? call.copyWith(
              state: CallState.ended,
              endedAt: DateTime.now(),
              durationSec: seconds,
            )
          : call,
  ];
}

final callsProvider = NotifierProvider<CallsNotifier, List<CallLog>>(
  CallsNotifier.new,
);
