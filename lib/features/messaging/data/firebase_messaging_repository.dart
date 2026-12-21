import 'package:firebase_core/firebase_core.dart';

import '../../../core/firebase/firebase_failure.dart';
import '../domain/chat_message.dart';
import '../domain/conversation.dart';
import 'firestore_messaging_datasource.dart';

/// Firestore-backed repository for parent-teacher messaging.
class FirebaseMessagingRepository {
  FirebaseMessagingRepository({FirestoreMessagingDataSource? dataSource})
    : _dataSource = dataSource ?? FirestoreMessagingDataSource();

  final FirestoreMessagingDataSource _dataSource;

  Future<List<Conversation>> getConversationsForUser(String userId) =>
      _run(() => _dataSource.fetchConversationsForUser(userId));

  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String senderId,
    required String receiverId,
    required String content,
  }) => _run(
    () => _dataSource.sendMessage(
      conversationId: conversationId,
      senderId: senderId,
      receiverId: receiverId,
      content: content,
    ),
  );

  Future<void> markAsRead({
    required String conversationId,
    required String readerId,
  }) => _run(
    () => _dataSource.markAsRead(
      conversationId: conversationId,
      readerId: readerId,
    ),
  );

  Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (error) {
      throw mapFirebaseException(error);
    } on FormatException catch (error) {
      throw FirebaseFailure(FirebaseFailureKind.invalidData, error.message);
    } on TypeError {
      throw const FirebaseFailure(
        FirebaseFailureKind.invalidData,
        'Invalid messaging data received from Firestore.',
      );
    }
  }
}
