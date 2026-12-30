// statuses/{statusId} dan statusViews/{statusId}/views/{uid}
//
// Keputusan desain: satu kali kirim = satu dokumen statuses (kedaluwarsa 24 jam
// sendiri-sendiri). UI mengelompokkan dokumen per uid. Dengan begitu penanda
// "sudah dilihat" per dokumen tetap akurat.
// Dinamai StatusStory agar tidak tertukar dengan MessageStatus.

import 'enums.dart';
import 'model_parsing.dart';

class StatusItem {
  const StatusItem({
    required this.type,
    this.url,
    this.text = '',
    this.bgColor,
    this.duration = const Duration(seconds: 5),
  });

  factory StatusItem.fromMap(Map<String, Object?> map) => StatusItem(
    type: enumFrom(StatusItemType.values, map['type'], StatusItemType.text),
    url: stringOrNull(map['url']),
    text: stringFrom(map['text']),
    bgColor: intOrNull(map['bgColor']),
    duration: Duration(milliseconds: intOrNull(map['durationMs']) ?? 5000),
  );

  final StatusItemType type;
  final String? url;

  /// Isi status teks, atau caption untuk status gambar.
  final String text;

  /// Warna latar ARGB 32-bit (hanya status teks).
  final int? bgColor;
  final Duration duration;

  Map<String, Object?> toMap() => {
    'type': type.name,
    'url': url,
    'text': text,
    'bgColor': bgColor,
    'durationMs': duration.inMilliseconds,
  };
}

class StatusStory {
  const StatusStory({
    required this.id,
    required this.uid,
    required this.items,
    required this.expiresAt,
    this.createdAt,
  });

  factory StatusStory.fromMap(String id, Map<String, Object?> map) {
    final rawItems = map['items'];
    return StatusStory(
      id: id,
      uid: stringFrom(map['uid']),
      items: [
        if (rawItems is List)
          for (final raw in rawItems)
            if (mapOrNull(raw) case final item?) StatusItem.fromMap(item),
      ],
      createdAt: dateFrom(map['createdAt']),
      expiresAt:
          dateFrom(map['expiresAt']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  final String id;
  final String uid;
  final List<StatusItem> items;
  final DateTime? createdAt;
  final DateTime expiresAt;

  bool isExpiredAt(DateTime now) => !expiresAt.isAfter(now);

  Map<String, Object?> toMap() => {
    'uid': uid,
    'items': [for (final item in items) item.toMap()],
    'createdAt': timestampFrom(createdAt),
    'expiresAt': timestampFrom(expiresAt),
  };
}

class StatusView {
  const StatusView({required this.viewerId, this.viewedAt});

  factory StatusView.fromMap(String viewerId, Map<String, Object?> map) =>
      StatusView(viewerId: viewerId, viewedAt: dateFrom(map['viewedAt']));

  final String viewerId;
  final DateTime? viewedAt;

  Map<String, Object?> toMap() => {'viewedAt': timestampFrom(viewedAt)};
}
