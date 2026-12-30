import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/routes.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../data/mock/mock_chat_store.dart';
import '../../../data/mock/mock_contacts.dart';
import '../../../data/mock/mock_feed.dart';
import '../../../data/models/enums.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/empty_state.dart';

class CallsScreen extends ConsumerWidget {
  const CallsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calls = ref.watch(callsProvider);
    final material = MaterialLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(callsProvider),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (calls.isEmpty)
            EmptyState(
              icon: Icons.call_outlined,
              title: context.l10n.noResults,
            ),
          for (final call in calls)
            Builder(
              builder: (context) {
                final out = call.isOutgoingFor(mockUid);
                final missed = call.isMissedFor(mockUid);
                final peer = out ? call.calleeId : call.callerId;
                final name = mockContacts[peer] ?? peer;
                final at = call.startedAt ?? DateTime.now();
                return ListTile(
                  leading: Avatar(name: name),
                  title: Text(
                    name,
                    style: TextStyle(
                      color: missed ? context.colors.error : null,
                    ),
                  ),
                  subtitle: Row(
                    children: [
                      Icon(
                        missed
                            ? Icons.call_missed
                            : out
                            ? Icons.call_made
                            : Icons.call_received,
                        size: 16,
                        color: missed ? Colors.red : null,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${material.formatShortDate(at)} '
                        '${material.formatTimeOfDay(TimeOfDay.fromDateTime(at), alwaysUse24HourFormat: true)}',
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    tooltip: context.l10n.callTitle,
                    icon: Icon(
                      call.type == CallType.video
                          ? Icons.videocam
                          : Icons.call,
                    ),
                    onPressed: () {
                      final id = ref
                          .read(callsProvider.notifier)
                          .start(call.chatId, peer, call.type);
                      context.push(Routes.callPath(id));
                    },
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
