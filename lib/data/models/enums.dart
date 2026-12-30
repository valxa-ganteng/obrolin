// Semua enum disimpan ke Firestore sebagai `name` (string), bukan index,
// supaya urutan enum boleh berubah tanpa merusak data lama.

enum PrivacyAudience { all, contacts, nobody }

enum ChatType { direct, group }

enum MessageType { text, image, video, audio, doc, location, system }

/// `sending` hanya state lokal (belum sampai server). Lihat Message.toMap.
enum MessageStatus { sending, sent, delivered, read }

enum StatusItemType { text, image }

enum CallType { voice, video }

enum CallState { ringing, ongoing, missed, ended }

enum DevicePlatform { android, ios, web }

/// Parse nama enum; nilai tak dikenal jatuh ke [fallback].
T enumFrom<T extends Enum>(List<T> values, Object? name, T fallback) {
  for (final value in values) {
    if (value.name == name) {
      return value;
    }
  }
  return fallback;
}
