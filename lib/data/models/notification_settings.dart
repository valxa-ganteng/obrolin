// devices/{uid} field `notifications`. Disimpan di server karena Cloud Function
// perlu membacanya sebelum mengirim push.

class NotificationSettings {
  const NotificationSettings({
    this.messages = true,
    this.groups = true,
    this.calls = true,
    this.statuses = true,
  });

  factory NotificationSettings.fromMap(Map<String, Object?>? map) =>
      NotificationSettings(
        messages: map?['messages'] != false,
        groups: map?['groups'] != false,
        calls: map?['calls'] != false,
        statuses: map?['statuses'] != false,
      );

  final bool messages;
  final bool groups;
  final bool calls;
  final bool statuses;

  Map<String, Object?> toMap() => {
    'messages': messages,
    'groups': groups,
    'calls': calls,
    'statuses': statuses,
  };

  NotificationSettings copyWith({
    bool? messages,
    bool? groups,
    bool? calls,
    bool? statuses,
  }) => NotificationSettings(
    messages: messages ?? this.messages,
    groups: groups ?? this.groups,
    calls: calls ?? this.calls,
    statuses: statuses ?? this.statuses,
  );
}
