// users/{uid}
//
// Keputusan desain (berbeda dari spek awal):
// - lastSeen & isOnline pindah ke presence/{uid} (lihat presence.dart).
//   Rules Firestore tidak bisa menyembunyikan field tertentu dalam satu
//   dokumen, jadi privasi "last seen" hanya bisa ditegakkan kalau terpisah.
// - fcmTokens tidak disimpan di sini karena dokumen user bisa dibaca orang
//   lain. Satu-satunya sumber token: devices/{uid}/tokens/{token}.
// - Privasi photo & about ditegakkan di client (keterbatasan yang disengaja).

import 'model_parsing.dart';
import 'privacy_settings.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.phone,
    required this.displayName,
    this.about = '',
    this.photoUrl,
    this.privacy = const PrivacySettings(),
    this.createdAt,
    this.updatedAt,
  });

  factory AppUser.fromMap(String uid, Map<String, Object?> map) => AppUser(
    uid: uid,
    phone: stringFrom(map['phone']),
    displayName: stringFrom(map['displayName']),
    about: stringFrom(map['about']),
    photoUrl: stringOrNull(map['photoUrl']),
    privacy: PrivacySettings.fromMap(mapOrNull(map['privacy'])),
    createdAt: dateFrom(map['createdAt']),
    updatedAt: dateFrom(map['updatedAt']),
  );

  final String uid;

  /// Format E.164, mis. +628123456789.
  final String phone;
  final String displayName;
  final String about;
  final String? photoUrl;
  final PrivacySettings privacy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toMap() => {
    'uid': uid,
    'phone': phone,
    'displayName': displayName,
    'about': about,
    'photoUrl': photoUrl,
    'privacy': privacy.toMap(),
    'createdAt': timestampFrom(createdAt),
    'updatedAt': timestampFrom(updatedAt),
  };

  /// [photoUrl] berupa fungsi supaya bisa sengaja di-set ke null (hapus foto).
  AppUser copyWith({
    String? displayName,
    String? about,
    String? Function()? photoUrl,
    PrivacySettings? privacy,
    DateTime? updatedAt,
  }) => AppUser(
    uid: uid,
    phone: phone,
    displayName: displayName ?? this.displayName,
    about: about ?? this.about,
    photoUrl: photoUrl == null ? this.photoUrl : photoUrl(),
    privacy: privacy ?? this.privacy,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
