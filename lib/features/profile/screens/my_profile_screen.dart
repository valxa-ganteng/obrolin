// Dipakai juga oleh /auth/profile-setup. Ganti foto menyusul (image picker).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/routes.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../data/mock/mock_account.dart';
import '../../../shared/widgets/avatar.dart';

class MyProfileScreen extends ConsumerStatefulWidget {
  const MyProfileScreen({super.key, this.setup = false});

  final bool setup;

  @override
  ConsumerState<MyProfileScreen> createState() => _MyProfileState();
}

class _MyProfileState extends ConsumerState<MyProfileScreen> {
  late final _name = TextEditingController(
    text: ref.read(accountProvider).name,
  );
  late final _about = TextEditingController(
    text: ref.read(accountProvider).about,
  );

  @override
  void dispose() {
    _name.dispose();
    _about.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      return;
    }
    ref
        .read(accountProvider.notifier)
        .change((a) => a.copyWith(name: name, about: _about.text.trim()));
    if (widget.setup) {
      context.go(Routes.chats);
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.setup ? l10n.profileSetupTitle : l10n.myProfileTitle,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: ValueListenableBuilder(
              valueListenable: _name,
              builder: (context, value, _) =>
                  Avatar(name: value.text, size: 112),
            ),
          ),
          TextField(
            controller: _name,
            maxLength: 25,
            decoration: InputDecoration(labelText: l10n.nameLabel),
          ),
          TextField(
            controller: _about,
            maxLength: 139,
            decoration: InputDecoration(labelText: l10n.about),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: Text(l10n.done)),
        ],
      ),
    );
  }
}
