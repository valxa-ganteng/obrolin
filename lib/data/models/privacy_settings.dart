import 'enums.dart';

class PrivacySettings {
  const PrivacySettings({
    this.lastSeen = PrivacyAudience.all,
    this.photo = PrivacyAudience.all,
    this.about = PrivacyAudience.all,
    this.status = PrivacyAudience.contacts,
    this.readReceipts = true,
  });

  factory PrivacySettings.fromMap(Map<String, Object?>? map) {
    const defaults = PrivacySettings();
    if (map == null) {
      return defaults;
    }
    return PrivacySettings(
      lastSeen: enumFrom(
        PrivacyAudience.values,
        map['lastSeen'],
        defaults.lastSeen,
      ),
      photo: enumFrom(PrivacyAudience.values, map['photo'], defaults.photo),
      about: enumFrom(PrivacyAudience.values, map['about'], defaults.about),
      status: enumFrom(PrivacyAudience.values, map['status'], defaults.status),
      readReceipts: map['readReceipts'] != false,
    );
  }

  final PrivacyAudience lastSeen;
  final PrivacyAudience photo;
  final PrivacyAudience about;

  /// Tambahan dari spek (dibutuhkan /settings/privacy -> status privacy).
  /// Status tidak pernah publik, jadi `all` diperlakukan sama dengan `contacts`.
  final PrivacyAudience status;

  final bool readReceipts;

  Map<String, Object?> toMap() => {
    'lastSeen': lastSeen.name,
    'photo': photo.name,
    'about': about.name,
    'status': status.name,
    'readReceipts': readReceipts,
  };

  PrivacySettings copyWith({
    PrivacyAudience? lastSeen,
    PrivacyAudience? photo,
    PrivacyAudience? about,
    PrivacyAudience? status,
    bool? readReceipts,
  }) => PrivacySettings(
    lastSeen: lastSeen ?? this.lastSeen,
    photo: photo ?? this.photo,
    about: about ?? this.about,
    status: status ?? this.status,
    readReceipts: readReceipts ?? this.readReceipts,
  );
}
