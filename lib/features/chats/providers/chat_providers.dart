import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/mock/mock_chat_store.dart';

// Tahap 4: cukup ganti provider ini dengan repository Firebase.
final chatStoreProvider = Provider((ref) => MockChatStore());

final chatsProvider = StreamProvider(
  (ref) => ref.watch(chatStoreProvider).watchChats(mockUid),
);

final chatProvider = StreamProvider.family(
  (ref, String id) => ref.watch(chatStoreProvider).watchChat(id),
);

final messagesProvider = StreamProvider.family(
  (ref, String id) =>
      ref.watch(chatStoreProvider).watchMessages(id, limit: 100),
);

final typingProvider = StreamProvider.family(
  (ref, String id) => ref.watch(chatStoreProvider).watchTyping(id),
);
