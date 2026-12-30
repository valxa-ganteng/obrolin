import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/constants/routes.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../data/mock/mock_chat_store.dart';
import '../../../data/mock/mock_contacts.dart';
import '../../../data/mock/mock_feed.dart';
import '../../../shared/widgets/avatar.dart';

class StatusScreen extends ConsumerWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stories = ref.watch(statusProvider);
    final seen = ref.watch(seenProvider);
    final mine = stories.any((s) => s.uid == mockUid);
    final others = {
      for (final s in stories)
        if (s.uid != mockUid) s.uid,
    };
    bool viewed(String uid) =>
        stories.where((s) => s.uid == uid).every((s) => seen.contains(s.id));

    Widget tile(String uid) {
      final name = mockContacts[uid] ?? uid;
      return ListTile(
        leading: CircleAvatar(
          radius: 27,
          backgroundColor: viewed(uid)
              ? context.chatColors.muted
              : AppTheme.primary,
          child: Avatar(name: name, size: 48),
        ),
        title: Text(name),
        onTap: () => context.push(Routes.statusViewPath(uid)),
      );
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: l10n.statusComposeTitle,
        onPressed: () => context.push(Routes.statusCompose),
        child: const Icon(Icons.edit),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(statusProvider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            ListTile(
              leading: Avatar(name: l10n.you),
              title: Text(l10n.myStatus),
              trailing: const Icon(Icons.add),
              onTap: () => context.push(
                mine
                    ? Routes.statusViewPath(mockUid)
                    : Routes.statusCompose,
              ),
            ),
            for (final (label, done) in [
              (l10n.recentUpdates, false),
              (l10n.viewedUpdates, true),
            ])
              if (others.any((u) => viewed(u) == done)) ...[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(label),
                ),
                for (final uid in others.where((u) => viewed(u) == done))
                  tile(uid),
              ],
          ],
        ),
      ),
    );
  }
}
