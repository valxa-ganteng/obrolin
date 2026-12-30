// calls/{callId}
//
// Keputusan desain:
// - participantIds (tambahan) = [callerId, calleeId], supaya riwayat panggilan
//   cukup satu query array-contains.
// - startedAt = waktu panggilan dibuat (mulai berdering), selalu terisi.
// - Ini hanya state/signaling. Belum ada audio/video sungguhan (perlu WebRTC
//   atau layanan panggilan, di luar stack saat ini).

import 'enums.dart';
import 'model_parsing.dart';

class CallLog {
  const CallLog({
    required this.id,
    required this.chatId,
    required this.callerId,
    required this.calleeId,
    required this.type,
    required this.state,
    this.startedAt,
    this.endedAt,
    this.durationSec = 0,
  });

  factory CallLog.fromMap(String id, Map<String, Object?> map) => CallLog(
    id: id,
    chatId: stringFrom(map['chatId']),
    callerId: stringFrom(map['callerId']),
    calleeId: stringFrom(map['calleeId']),
    type: enumFrom(CallType.values, map['type'], CallType.voice),
    state: enumFrom(CallState.values, map['state'], CallState.ended),
    startedAt: dateFrom(map['startedAt']),
    endedAt: dateFrom(map['endedAt']),
    durationSec: intOrNull(map['durationSec']) ?? 0,
  );

  final String id;
  final String chatId;
  final String callerId;
  final String calleeId;
  final CallType type;
  final CallState state;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int durationSec;

  bool isOutgoingFor(String uid) => callerId == uid;

  bool isMissedFor(String uid) => state == CallState.missed && calleeId == uid;

  Map<String, Object?> toMap() => {
    'chatId': chatId,
    'callerId': callerId,
    'calleeId': calleeId,
    'participantIds': [callerId, calleeId],
    'type': type.name,
    'state': state.name,
    'startedAt': timestampFrom(startedAt),
    'endedAt': timestampFrom(endedAt),
    'durationSec': durationSec,
  };

  CallLog copyWith({CallState? state, DateTime? endedAt, int? durationSec}) =>
      CallLog(
        id: id,
        chatId: chatId,
        callerId: callerId,
        calleeId: calleeId,
        type: type,
        state: state ?? this.state,
        startedAt: startedAt,
        endedAt: endedAt ?? this.endedAt,
        durationSec: durationSec ?? this.durationSec,
      );
}
