import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../data/mock/mock_account.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/privacy_settings.dart';

class PrivacySettingsScreen extends ConsumerWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final privacy = ref.watch(accountProvider).privacy;
    void save(PrivacySettings value) => ref
        .read(accountProvider.notifier)
        .change((a) => a.copyWith(privacy: value));

    Widget choice(
      String title,
      PrivacyAudience value,
      PrivacySettings Function(PrivacyAudience) apply,
    ) => ListTile(
      title: Text(title),
      trailing: DropdownButton<PrivacyAudience>(
        value: value,
        items: [
          for (final audience in PrivacyAudience.values)
            DropdownMenuItem(
              value: audience,
              child: Text(switch (audience) {
                PrivacyAudience.all => l10n.everyone,
                PrivacyAudience.contacts => l10n.myContacts,
                PrivacyAudience.nobody => l10n.nobody,
              }),
            ),
        ],
        onChanged: (v) => save(apply(v ?? value)),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyTitle)),
      body: ListView(
        children: [
          choice(
            l10n.lastSeen,
            privacy.lastSeen,
            (v) => privacy.copyWith(lastSeen: v),
          ),
          choice(
            l10n.profilePhoto,
            privacy.photo,
            (v) => privacy.copyWith(photo: v),
          ),
          choice(l10n.about, privacy.about, (v) => privacy.copyWith(about: v)),
          choice(
            l10n.tabStatus,
            privacy.status,
            (v) => privacy.copyWith(status: v),
          ),
          SwitchListTile(
            title: Text(l10n.readReceipts),
            value: privacy.readReceipts,
            onChanged: (v) => save(privacy.copyWith(readReceipts: v)),
          ),
        ],
      ),
    );
  }
}
