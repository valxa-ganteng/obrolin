abstract final class AppConstants {
  static const otpLength = 6;
  static const otpResendDelay = Duration(seconds: 60);
  static const messagePageSize = 40;
  static const statusLifetime = Duration(hours: 24);
  static const typingTimeout = Duration(seconds: 6);

  // Harus sama dengan batas di storage.rules.
  static const maxAvatarBytes = 5 * 1024 * 1024;
  static const maxMediaBytes = 25 * 1024 * 1024;

  static const defaultDialCode = '+62';
}
