import '../models/presence.dart';

abstract interface class PresenceRepository {
  /// Emit null kalau disembunyikan oleh privasi pemiliknya.
  Stream<Presence?> watchPresence(String uid);

  Future<void> goOnline(String uid);

  Future<void> goOffline(String uid);
}
