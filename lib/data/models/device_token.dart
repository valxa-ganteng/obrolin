// devices/{uid}/tokens/{token} — hanya bisa dibaca pemiliknya (dan server).

import 'enums.dart';
import 'model_parsing.dart';

class DeviceToken {
  const DeviceToken({
    required this.token,
    this.platform = DevicePlatform.android,
    this.lastActive,
  });

  factory DeviceToken.fromMap(String token, Map<String, Object?> map) =>
      DeviceToken(
        token: stringFrom(map['fcm'], token),
        platform: enumFrom(
          DevicePlatform.values,
          map['platform'],
          DevicePlatform.android,
        ),
        lastActive: dateFrom(map['lastActive']),
      );

  final String token;
  final DevicePlatform platform;
  final DateTime? lastActive;

  Map<String, Object?> toMap() => {
    'fcm': token,
    'platform': platform.name,
    'lastActive': timestampFrom(lastActive),
  };
}
