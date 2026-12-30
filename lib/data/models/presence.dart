// presence/{uid}
//
// Firestore tidak punya onDisconnect. Alur di Tahap 4:
// client menulis ke Realtime Database presence/{uid} + onDisconnect(),
// lalu Cloud Function menyalinnya ke Firestore presence/{uid}.

import 'model_parsing.dart';

class Presence {
  const Presence({required this.uid, this.isOnline = false, this.lastSeen});

  factory Presence.fromMap(String uid, Map<String, Object?> map) => Presence(
    uid: uid,
    isOnline: map['isOnline'] == true,
    lastSeen: dateFrom(map['lastSeen']),
  );

  final String uid;
  final bool isOnline;
  final DateTime? lastSeen;

  Map<String, Object?> toMap() => {
    'isOnline': isOnline,
    'lastSeen': timestampFrom(lastSeen),
  };
}
