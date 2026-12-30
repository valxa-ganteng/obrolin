// contacts/{uid}/list/{contactUid}

import 'model_parsing.dart';

class Contact {
  const Contact({required this.uid, required this.savedName, this.savedAt});

  factory Contact.fromMap(String uid, Map<String, Object?> map) => Contact(
    uid: uid,
    savedName: stringFrom(map['savedName']),
    savedAt: dateFrom(map['savedAt']),
  );

  final String uid;
  final String savedName;
  final DateTime? savedAt;

  Map<String, Object?> toMap() => {
    'savedName': savedName,
    'savedAt': timestampFrom(savedAt),
  };
}
