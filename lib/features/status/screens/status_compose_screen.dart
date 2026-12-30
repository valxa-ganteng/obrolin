// Cicilan ini hanya status teks; status gambar perlu image picker.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../../data/mock/mock_feed.dart';

class StatusComposeScreen extends ConsumerStatefulWidget {
  const StatusComposeScreen({super.key});

  @override
  ConsumerState<StatusComposeScreen> createState() => _ComposeState();
}

class _ComposeState extends ConsumerState<StatusComposeScreen> {
  static const _colors = [0xFF00695C, 0xFF1565C0, 0xFF6A1B9A, 0xFFAD1457];

  int _color = _colors.first;
  String _text = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(_color),
      appBar: AppBar(title: Text(context.l10n.statusComposeTitle)),
      floatingActionButton: FloatingActionButton(
        tooltip: context.l10n.send,
        onPressed: () {
          if (_text.trim().isEmpty) {
            return;
          }
          ref.read(statusProvider.notifier).publish(_text.trim(), _color);
          context.pop();
        },
        child: const Icon(Icons.send),
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: TextField(
                autofocus: true,
                maxLines: null,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 28),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: context.l10n.messageHint,
                  hintStyle: const TextStyle(color: Colors.white70),
                ),
                onChanged: (v) => _text = v,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                for (final color in _colors)
                  GestureDetector(
                    onTap: () => setState(() => _color = color),
                    child: Container(
                      width: 36,
                      height: 36,
                      margin: const EdgeInsets.only(right: 12),
                      decoration: BoxDecoration(
                        color: Color(color),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: color == _color ? 4 : 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
