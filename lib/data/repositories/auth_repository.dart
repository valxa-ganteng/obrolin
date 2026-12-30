/// Hasil permintaan OTP.
class OtpSession {
  const OtpSession({
    required this.verificationId,
    this.resendToken,
    this.autoVerified = false,
  });

  final String verificationId;
  final int? resendToken;

  /// Android bisa memverifikasi SMS otomatis; layar OTP bisa dilewati.
  final bool autoVerified;
}

abstract interface class AuthRepository {
  String? get currentUid;

  /// Emit uid saat login, null saat logout.
  Stream<String?> watchAuthState();

  Future<OtpSession> sendOtp(String phoneE164, {int? resendToken});

  Future<void> verifyOtp({
    required String verificationId,
    required String smsCode,
  });

  Future<void> signOut();
}
