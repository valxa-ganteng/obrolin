import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../data/mock/mock_account.dart';
import '../../../data/models/notification_settings.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final n = ref.watch(accountProvider).notifications;
    Widget toggle(
      String title,
      bool value,
      NotificationSettings Function(bool) apply,
    ) => SwitchListTile(
      title: Text(title),
      value: value,
      onChanged: (v) => ref
          .read(accountProvider.notifier)
          .change((a) => a.copyWith(notifications: apply(v))),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationsTitle)),
      body: ListView(
        children: [
          toggle(l10n.tabChats, n.messages, (v) => n.copyWith(messages: v)),
          toggle(l10n.groups, n.groups, (v) => n.copyWith(groups: v)),
          toggle(l10n.tabCalls, n.calls, (v) => n.copyWith(calls: v)),
          toggle(l10n.tabStatus, n.statuses, (v) => n.copyWith(statuses: v)),
        ],
      ),
    );
  }
}
