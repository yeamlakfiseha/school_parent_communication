import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../data/firebase_messaging_repository.dart';
import '../data/in_memory_messaging_repository.dart';
import '../domain/chat_message.dart';
import '../domain/conversation.dart';
import '../domain/messaging_repository.dart';

const defaultMessagingUserId = 'parent@parentlink.test';

final messagingRepositoryProvider = Provider<MessagingRepository>(
  (ref) => InMemoryMessagingRepository(),
);

final firebaseMessagingRepositoryProvider = Provider<FirebaseMessagingRepository?>(
  (ref) => ref.watch(useFirebaseProvider) ? FirebaseMessagingRepository() : null,
);

final currentMessagingUserIdProvider = Provider<String>(
  (ref) => ref.watch(authControllerProvider).asData?.value?.id ??
      defaultMessagingUserId,
);

final messagingControllerProvider =
    NotifierProvider<MessagingController, List<Conversation>>(
  MessagingController.new,
);

final conversationByIdProvider = Provider.family<Conversation?, String>(
  (ref, conversationId) {
    final conversations = ref.watch(messagingControllerProvider);
    for (final conversation in conversations) {
      if (conversation.id == conversationId) return conversation;
    }
    return null;
  },
);

class MessagingController extends Notifier<List<Conversation>> {
  @override
  List<Conversation> build() {
    final userId = ref.watch(currentMessagingUserIdProvider);
    final firebaseRepo = ref.watch(firebaseMessagingRepositoryProvider);
    if (firebaseRepo != null) {
      unawaited(_loadFromFirebase(firebaseRepo, userId));
      return const <Conversation>[];
    }
    return ref.watch(messagingRepositoryProvider).getConversationsForUser(userId);
  }

  Future<void> _loadFromFirebase(
    FirebaseMessagingRepository repository,
    String userId,
  ) async {
    final loaded = await repository.getConversationsForUser(userId);
    if (ref.mounted) {
      state = List<Conversation>.unmodifiable(loaded);
    }
  }

  bool sendMessage({
    required String conversationId,
    required String content,
  }) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return false;

    final senderId = ref.read(currentMessagingUserIdProvider);
    final conversation = state.cast<Conversation?>().firstWhere(
          (c) => c?.id == conversationId,
          orElse: () => null,
        );
    if (conversation == null) return false;

    final receiverId = senderId == conversation.teacherId
        ? conversation.parentId
        : conversation.teacherId;

    final firebaseRepo = ref.read(firebaseMessagingRepositoryProvider);
    if (firebaseRepo != null) {
      final optimistic = ChatMessage(
        id: 'pending-${DateTime.now().microsecondsSinceEpoch}',
        conversationId: conversationId,
        senderId: senderId,
        receiverId: receiverId,
        content: trimmed,
        createdAt: DateTime.now().toUtc(),
      );
      state = List<Conversation>.unmodifiable([
        for (final c in state)
          if (c.id == conversationId)
            c.copyWith(messages: [...c.messages, optimistic])
          else
            c,
      ]);
      unawaited(
        firebaseRepo
            .sendMessage(
              conversationId: conversationId,
              senderId: senderId,
              receiverId: receiverId,
              content: trimmed,
            )
            .then((_) => _loadFromFirebase(firebaseRepo, senderId)),
      );
      return true;
    }

    final repository = ref.read(messagingRepositoryProvider);
    repository.sendMessage(
      conversationId: conversationId,
      senderId: senderId,
      receiverId: receiverId,
      content: trimmed,
    );
    state = List<Conversation>.unmodifiable(
      repository.getConversationsForUser(senderId),
    );
    return true;
  }

  void markAsRead(String conversationId) {
    final readerId = ref.read(currentMessagingUserIdProvider);
    final firebaseRepo = ref.read(firebaseMessagingRepositoryProvider);
    if (firebaseRepo != null) {
      state = List<Conversation>.unmodifiable([
        for (final c in state)
          if (c.id == conversationId)
            c.copyWith(
              messages: [
                for (final m in c.messages)
                  if (m.receiverId == readerId && !m.isRead)
                    m.copyWith(isRead: true)
                  else
                    m,
              ],
            )
          else
            c,
      ]);
      unawaited(
        firebaseRepo.markAsRead(
          conversationId: conversationId,
          readerId: readerId,
        ),
      );
      return;
    }

    final repository = ref.read(messagingRepositoryProvider);
    repository.markAsRead(
      conversationId: conversationId,
      readerId: readerId,
    );
    state = List<Conversation>.unmodifiable(
      repository.getConversationsForUser(readerId),
    );
  }
}
