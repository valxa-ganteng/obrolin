import '../models/enums.dart';
import 'mock_chat_store.dart';

/// Kontak contoh: uid -> nama.
const mockContacts = {
  'c1': 'Rina Kartika',
  'c3': 'Andi Pratama',
  'c4': 'Dewi Lestari',
  'c5': 'Bagas Saputra',
};

extension MockContactsX on MockChatStore {
  /// Buka chat direct yang sudah ada, atau buat baru dengan nama kontak.
  Future<String> openContact(String peerUid) async {
    final chats = await watchChats(mockUid).first;
    for (final chat in chats) {
      if (chat.type == ChatType.direct && chat.memberIds.contains(peerUid)) {
        return chat.id;
      }
    }
    final id = await getOrCreateDirectChat(uid: mockUid, peerUid: peerUid);
    await setTitle(id, mockContacts[peerUid] ?? peerUid);
    return id;
  }
}
