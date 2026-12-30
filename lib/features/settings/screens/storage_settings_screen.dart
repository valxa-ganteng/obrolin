import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../data/mock/mock_account.dart';

class StorageSettingsScreen extends ConsumerWidget {
  const StorageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = ref.watch(accountProvider).cacheMb;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.storageTitle)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.data_usage),
            title: Text(context.l10n.cacheUsed),
            trailing: Text('$size MB'),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: size == 0
                  ? null
                  : () => ref
                        .read(accountProvider.notifier)
                        .change((a) => a.copyWith(cacheMb: 0)),
              child: Text(context.l10n.clearCache),
            ),
          ),
        ],
      ),
    );
  }
}
