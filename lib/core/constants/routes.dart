abstract final class Routes {
  static const dev = '/dev';
  static const devWidgets = '/dev/widgets';

  static const authPhone = '/auth/phone';
  static const authOtp = '/auth/otp';
  static const authProfileSetup = '/auth/profile-setup';

  static const chats = '/chats';
  static const newChat = '/chat/new';
  static const chatRoom = '/chat/:id';

  static const status = '/status';
  static const statusCompose = '/status/compose';

  /// :id = uid pemilik status (viewer memutar semua status aktif miliknya).
  static const statusView = '/status/view/:id';

  static const calls = '/calls';
  static const call = '/call/:id';

  static const media = '/media/:chatId';

  static const settings = '/settings';
  static const settingsPrivacy = '/settings/privacy';
  static const settingsNotifications = '/settings/notifications';
  static const settingsStorage = '/settings/storage';

  static const profileMe = '/profile/me';
  static const profile = '/profile/:uid';

  static String chatRoomPath(String chatId) => '/chat/$chatId';
  static String chatInfoPath(String chatId) => '/chat/$chatId/info';
  static String chatSearchPath(String chatId) => '/chat/$chatId/search';
  static String mediaPath(String chatId) => '/media/$chatId';
  static String statusViewPath(String uid) => '/status/view/$uid';
  static String callPath(String callId) => '/call/$callId';
  static String profilePath(String uid) => '/profile/$uid';
}
