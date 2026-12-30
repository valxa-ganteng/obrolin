// Satu-satunya tempat path Firestore, Storage, dan Realtime Database ditulis.
// Baru dipakai di Tahap 4 (setelah Firebase.initializeApp).

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';

typedef JsonCollection = CollectionReference<Map<String, dynamic>>;
typedef JsonDocument = DocumentReference<Map<String, dynamic>>;

class FirebaseRefs {
  FirebaseRefs({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    FirebaseDatabase? database,
  }) : firestore = firestore ?? FirebaseFirestore.instance,
       storage = storage ?? FirebaseStorage.instance,
       database = database ?? FirebaseDatabase.instance;

  final FirebaseFirestore firestore;
  final FirebaseStorage storage;
  final FirebaseDatabase database;

  // Firestore
  JsonCollection get users => firestore.collection('users');
  JsonCollection get phoneIndex => firestore.collection('phoneIndex');
  JsonCollection get presence => firestore.collection('presence');
  JsonCollection get chats => firestore.collection('chats');
  JsonCollection get messages => firestore.collection('messages');
  JsonCollection get statuses => firestore.collection('statuses');
  JsonCollection get calls => firestore.collection('calls');

  JsonCollection typing(String chatId) =>
      chats.doc(chatId).collection('typing');

  JsonCollection statusViews(String statusId) =>
      firestore.collection('statusViews').doc(statusId).collection('views');

  JsonCollection contacts(String uid) =>
      firestore.collection('contacts').doc(uid).collection('list');

  JsonDocument device(String uid) => firestore.collection('devices').doc(uid);

  JsonCollection deviceTokens(String uid) => device(uid).collection('tokens');

  // Realtime Database
  DatabaseReference presenceNode(String uid) => database.ref('presence/$uid');

  // Storage
  Reference avatarFile(String uid, String fileName) =>
      storage.ref('avatars/$uid/$fileName');

  Reference chatFile(String chatId, String fileName) =>
      storage.ref('chats/$chatId/$fileName');

  Reference statusFile(String uid, String fileName) =>
      storage.ref('statuses/$uid/$fileName');
}
