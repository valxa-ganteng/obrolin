import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/routes.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../data/mock/mock_account.dart';
import '../../../shared/widgets/avatar.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final account = ref.watch(accountProvider);
    Widget item(IconData icon, String title, VoidCallback onTap) =>
        ListTile(leading: Icon(icon), title: Text(title), onTap: onTap);
    void info(String text) => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(content: Text(text)),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          ListTile(
            leading: Avatar(name: account.name),
            title: Text(account.name.isEmpty ? l10n.you : account.name),
            subtitle: Text(account.about),
            onTap: () => context.push(Routes.profileMe),
          ),
          const Divider(),
          item(Icons.vpn_key, l10n.account, () => info(account.phone)),
          item(
            Icons.lock_outline,
            l10n.privacyTitle,
            () => context.push(Routes.settingsPrivacy),
          ),
          item(
            Icons.notifications_none,
            l10n.notificationsTitle,
            () => context.push(Routes.settingsNotifications),
          ),
          item(
            Icons.data_usage,
            l10n.storageTitle,
            () => context.push(Routes.settingsStorage),
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.language),
            trailing: DropdownButton<String>(
              value: account.locale.languageCode,
              items: const [
                DropdownMenuItem(value: 'id', child: Text('ID')),
                DropdownMenuItem(value: 'en', child: Text('EN')),
              ],
              onChanged: (v) => ref
                  .read(accountProvider.notifier)
                  .change((a) => a.copyWith(locale: Locale(v ?? 'id'))),
            ),
          ),
          item(Icons.help_outline, l10n.help, () => info(l10n.helpText)),
          item(Icons.logout, l10n.logout, () {
            ref.invalidate(accountProvider);
            context.go(Routes.authPhone);
          }),
        ],
      ),
    );
  }
}
