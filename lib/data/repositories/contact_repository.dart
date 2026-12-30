import '../models/contact.dart';

abstract interface class ContactRepository {
  Stream<List<Contact>> watchContacts(String uid);

  Future<void> saveContact(String uid, Contact contact);

  Future<void> removeContact(String uid, String contactUid);
}
