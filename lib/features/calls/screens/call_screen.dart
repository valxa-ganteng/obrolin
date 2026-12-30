// Hanya UI dan state: tidak ada audio/video sungguhan (perlu WebRTC).

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../data/mock/mock_contacts.dart';
import '../../../data/mock/mock_feed.dart';
import '../../../data/models/enums.dart';
import '../../../shared/widgets/avatar.dart';
import '../../../shared/widgets/empty_state.dart';

class CallScreen extends ConsumerStatefulWidget {
  const CallScreen({required this.callId, super.key});

  final String callId;

  @override
  ConsumerState<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends ConsumerState<CallScreen> {
  Timer? _timer;
  int _ticks = 0;
  final _on = <IconData>{};

  // Mock: dianggap diangkat setelah 2 detik.
  int get _seconds => _ticks > 2 ? _ticks - 2 : 0;

  @override
  void initState() {
    super.initState();
    if (ref.read(callsProvider).any((c) => c.id == widget.callId)) {
      _timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => setState(() => _ticks++),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Widget _toggle(IconData icon, String label) => IconButton.filledTonal(
    tooltip: label,
    isSelected: _on.contains(icon),
    icon: Icon(icon),
    onPressed: () => setState(() {
      if (!_on.remove(icon)) {
        _on.add(icon);
      }
    }),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final call = ref
        .watch(callsProvider)
        .where((c) => c.id == widget.callId)
        .firstOrNull;
    if (call == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(icon: Icons.call_outlined, title: l10n.noResults),
      );
    }
    final peer = call.calleeId == 'me' ? call.callerId : call.calleeId;
    final name = mockContacts[peer] ?? peer;
    final time =
        '${_seconds ~/ 60}:${(_seconds % 60).toString().padLeft(2, '0')}';

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && call.state == CallState.ringing) {
          ref.read(callsProvider.notifier).finish(call.id, _seconds);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              children: [
                const SizedBox(height: 48),
                Avatar(name: name, size: 140),
                const SizedBox(height: 16),
                Text(name, style: context.textTheme.headlineSmall),
                Text(_ticks > 2 ? time : l10n.ringing),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _toggle(Icons.volume_off, l10n.mute),
                    _toggle(Icons.volume_up, l10n.speaker),
                    _toggle(Icons.videocam, l10n.videoCall),
                    IconButton.filled(
                      tooltip: l10n.endCall,
                      style: IconButton.styleFrom(backgroundColor: Colors.red),
                      icon: const Icon(Icons.call_end, color: Colors.white),
                      onPressed: context.pop,
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
