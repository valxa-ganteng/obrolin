import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/routes.dart';
import '../features/auth/screens/otp_screen.dart';
import '../features/auth/screens/phone_screen.dart';
import '../features/auth/screens/profile_setup_screen.dart';
import '../features/calls/screens/call_screen.dart';
import '../features/calls/screens/calls_screen.dart';
import '../features/chat_room/screens/chat_info_screen.dart';
import '../features/chat_room/screens/chat_media_screen.dart';
import '../features/chat_room/screens/chat_room_screen.dart';
import '../features/chat_room/screens/chat_search_screen.dart';
import '../features/chats/screens/chats_screen.dart';
import '../features/contacts/screens/new_chat_screen.dart';
import '../features/profile/screens/contact_profile_screen.dart';
import '../features/profile/screens/my_profile_screen.dart';
import '../features/settings/screens/notification_settings_screen.dart';
import '../features/settings/screens/privacy_settings_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/settings/screens/storage_settings_screen.dart';
import '../features/status/screens/status_compose_screen.dart';
import '../features/status/screens/status_screen.dart';
import '../features/status/screens/status_view_screen.dart';
import '../shared/widgets/home_shell.dart';
import '../shared/widgets/not_found_screen.dart';
import 'dev/route_index_screen.dart';
import 'dev/widget_gallery_screen.dart';

// Redirect berdasarkan status login ditambahkan bersama repository auth.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    // Build debug dibuka di daftar route agar semua layar bisa dicek.
    initialLocation: kDebugMode ? Routes.dev : Routes.chats,
    errorBuilder: (context, state) => const NotFoundScreen(),
    routes: [
      if (kDebugMode)
        GoRoute(
          path: Routes.dev,
          builder: (context, state) => const RouteIndexScreen(),
        ),

      if (kDebugMode)
        GoRoute(
          path: Routes.devWidgets,
          builder: (context, state) => const WidgetGalleryScreen(),
        ),

      // Auth
      GoRoute(
        path: Routes.authPhone,
        builder: (context, state) => const PhoneScreen(),
      ),
      GoRoute(
        path: Routes.authOtp,
        builder: (context, state) => const OtpScreen(),
      ),
      GoRoute(
        path: Routes.authProfileSetup,
        builder: (context, state) => const ProfileSetupScreen(),
      ),

      // Tab utama: tiap tab menyimpan posisi scroll-nya sendiri.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            HomeShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.chats,
                builder: (context, state) => const ChatsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.status,
                builder: (context, state) => const StatusScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.calls,
                builder: (context, state) => const CallsScreen(),
              ),
            ],
          ),
        ],
      ),

      // Chat. newChat harus sebelum chatRoom agar "new" tidak dianggap :id.
      GoRoute(
        path: Routes.newChat,
        builder: (context, state) => const NewChatScreen(),
      ),
      GoRoute(
        path: Routes.chatRoom,
        builder: (context, state) =>
            ChatRoomScreen(chatId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'info',
            builder: (context, state) =>
                ChatInfoScreen(chatId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'search',
            builder: (context, state) =>
                ChatSearchScreen(chatId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: Routes.media,
        builder: (context, state) =>
            ChatMediaScreen(chatId: state.pathParameters['chatId']!),
      ),

      // Status & panggilan layar penuh
      GoRoute(
        path: Routes.statusCompose,
        builder: (context, state) => const StatusComposeScreen(),
      ),
      GoRoute(
        path: Routes.statusView,
        builder: (context, state) =>
            StatusViewScreen(uid: state.pathParameters['id']!),
      ),
      GoRoute(
        path: Routes.call,
        builder: (context, state) =>
            CallScreen(callId: state.pathParameters['id']!),
      ),

      // Pengaturan
      GoRoute(
        path: Routes.settings,
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            path: 'privacy',
            builder: (context, state) => const PrivacySettingsScreen(),
          ),
          GoRoute(
            path: 'notifications',
            builder: (context, state) => const NotificationSettingsScreen(),
          ),
          GoRoute(
            path: 'storage',
            builder: (context, state) => const StorageSettingsScreen(),
          ),
        ],
      ),

      // Profil. "me" harus sebelum :uid.
      GoRoute(
        path: Routes.profileMe,
        builder: (context, state) => const MyProfileScreen(),
      ),
      GoRoute(
        path: Routes.profile,
        builder: (context, state) =>
            ContactProfileScreen(uid: state.pathParameters['uid']!),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
