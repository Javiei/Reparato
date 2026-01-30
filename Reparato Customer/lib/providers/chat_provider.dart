import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/message_model.dart';
import '../repositories/chat_repository.dart';

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository();
});

final chatMessagesProvider = StreamProvider.family<List<Message>, String>((
  ref,
  bookingId,
) {
  return ref.watch(chatRepositoryProvider).getMessages(bookingId);
});
