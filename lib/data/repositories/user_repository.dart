import '../models/app_user.dart';
import '../models/privacy_settings.dart';

abstract interface class UserRepository {
  Stream<AppUser?> watchUser(String uid);

  Future<AppUser?> getUser(String uid);

  /// Lewat phoneIndex/{phone}; koleksi users tidak bisa di-list.
  Future<AppUser?> findByPhone(String phoneE164);

  /// Buat/perbarui profil sekaligus phoneIndex.
  Future<void> saveProfile(AppUser user);

  Future<void> updatePrivacy(String uid, PrivacySettings privacy);
}
