// Preview semua widget shared. Hanya terdaftar di build debug.
// Teks contoh diambil dari l10n agar tidak ada string hardcode.

import 'package:material_ui/material_ui.dart';

import '../../core/extensions/context_extensions.dart';
import '../../data/models/enums.dart';
import '../../shared/widgets/avatar.dart';
import '../../shared/widgets/bubble.dart';
import '../../shared/widgets/chat_app_bar.dart';
import '../../shared/widgets/date_divider.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/input_bar.dart';
import '../../shared/widgets/typing_indicator.dart';
import '../../shared/widgets/unread_badge.dart';
import '../theme.dart';

class WidgetGalleryScreen extends StatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  State<WidgetGalleryScreen> createState() => _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends State<WidgetGalleryScreen> {
  String? _lastSent;
  bool _replying = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final sent = _lastSent;

    return Scaffold(
      backgroundColor: context.chatColors.background,
      appBar: ChatAppBar(name: l10n.sampleName, subtitle: l10n.online),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                DateDivider(date: now),
                Bubble(
                  isMine: false,
                  time: now,
                  child: Text(l10n.sampleIncoming),
                ),
                for (final status in MessageStatus.values)
                  Bubble(
                    isMine: true,
                    time: now,
                    status: status,
                    child: Text(l10n.sampleOutgoing),
                  ),
                if (sent != null)
                  Bubble(isMine: true, time: now, child: Text(sent)),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: TypingIndicator(),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Avatar(name: l10n.sampleName),
                    const Avatar(name: ''),
                    const UnreadBadge(count: 3),
                    const UnreadBadge(count: 120),
                  ],
                ),
                EmptyState(
                  icon: Icons.chat_bubble_outline,
                  title: l10n.emptyChatsTitle,
                  message: l10n.emptyChatsMessage,
                  actionLabel: l10n.newChatTitle,
                  onAction: () {},
                ),
              ],
            ),
          ),
          InputBar(
            onSend: (text) => setState(() => _lastSent = text),
            replyPreview: _replying ? l10n.sampleIncoming : null,
            onCancelReply: () => setState(() => _replying = false),
          ),
        ],
      ),
    );
  }
}
