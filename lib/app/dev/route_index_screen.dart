// Alat bantu debug: daftar semua route. Tidak terdaftar di build release.

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/routes.dart';
import '../../core/extensions/context_extensions.dart';

class RouteIndexScreen extends StatelessWidget {
  const RouteIndexScreen({super.key});

  static const _tabs = {Routes.chats, Routes.status, Routes.calls};

  static final sampleLocations = <String>[
    Routes.authPhone,
    Routes.authOtp,
    Routes.authProfileSetup,
    Routes.chats,
    Routes.newChat,
    Routes.chatRoomPath('demo'),
    Routes.chatInfoPath('demo'),
    Routes.chatSearchPath('demo'),
    Routes.mediaPath('demo'),
    Routes.status,
    Routes.statusCompose,
    Routes.statusViewPath('demo'),
    Routes.calls,
    Routes.callPath('demo'),
    Routes.settings,
    Routes.settingsPrivacy,
    Routes.settingsNotifications,
    Routes.settingsStorage,
    Routes.profileMe,
    Routes.profilePath('demo'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.devTitle),
        actions: [
          IconButton(
            onPressed: () => context.push(Routes.devWidgets),
            icon: const Icon(Icons.widgets_outlined),
          ),
        ],
      ),
      body: ListView.builder(
        itemCount: sampleLocations.length,
        itemBuilder: (context, index) {
          final location = sampleLocations[index];
          return ListTile(
            title: Text(location),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Tab milik shell dibuka dengan go; push akan menduplikasi shell.
              if (_tabs.contains(location)) {
                context.go(location);
              } else {
                context.push(location);
              }
            },
          );
        },
      ),
    );
  }
}
